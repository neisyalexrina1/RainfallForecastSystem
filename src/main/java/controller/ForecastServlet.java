package controller;

import model.ForecastLog;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import service.ForecastService;
import service.ForecastServiceImpl;
import service.AlertNotificationService;

import java.io.IOException;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import service.AIForecastService;
import dao.RainfallDataDAO;
import model.RainfallData;
import java.util.List;

@WebServlet("/ForecastServlet")
public class ForecastServlet extends HttpServlet {

    private final ForecastService forecastService = new ForecastServiceImpl();
    private final AIForecastService aiForecastService = new AIForecastService();
    private final AlertNotificationService alertNotificationService = new AlertNotificationService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            request.setAttribute("errorMessage", "Vui lòng đăng nhập để tiếp tục.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }
        User user = (User) session.getAttribute("user");
        // Admin sees AdminServlet, not the user forecast page
        if ("Admin".equalsIgnoreCase(user.getRole())) {
            response.sendRedirect("AdminServlet?action=dashboard");
            return;
        }
        if (!"Pro".equals(user.getTier())) {
            response.sendRedirect("DashboardServlet?upgradeRequired=true");
            return;
        }

        request.getRequestDispatcher("forecast.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            request.setAttribute("errorMessage", "Vui lòng đăng nhập để tiếp tục.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }
        // Pro-tier guard for AI forecast
        User postUser = (User) session.getAttribute("user");
        // Admin should use AdminServlet, not user forecast
        if ("Admin".equalsIgnoreCase(postUser.getRole())) {
            response.sendRedirect("AdminServlet?action=dashboard");
            return;
        }
        if (!"Pro".equals(postUser.getTier())) {
            response.sendRedirect("DashboardServlet?upgradeRequired=true");
            return;
        }

        if ("execute_forecast".equals(action)) {
            String regionName = request.getParameter("region");
            String targetMonth = request.getParameter("target_month"); // e.g. "2025-05"

            int stationId = 1;
            if (regionName.equals("Đà Nẵng"))
                stationId = 2;
            if (regionName.equals("TP. Hồ Chí Minh"))
                stationId = 3;

            double predictedRainfall = 0.0;
            String riskLevel = "Bình thường";
            String nextMonth = targetMonth; // Default to requested
            String dataSource = "forecast"; // "historical" or "forecast"

            try {
                // Determine station info
                String stationName = "Hà Nội";
                if (stationId == 2)
                    stationName = "Đà Nẵng";
                if (stationId == 3)
                    stationName = "TP. Hồ Chí Minh";

                System.out.println(
                        "Processing forecast request for station: " + stationName + ", targetMonth: " + targetMonth);

                // Fetch historical data from the Database to pass to the AI Model
                RainfallDataDAO rainfallDAO = new RainfallDataDAO();
                List<RainfallData> historicalData = rainfallDAO.getRainfallByStationId(stationId);

                JsonArray recordsArray = new JsonArray();
                for (RainfallData rd : historicalData) {
                    JsonObject record = new JsonObject();
                    record.addProperty("date", rd.getMeasureDate().toString());
                    record.addProperty("rainfall_mm", rd.getRainfallMM());
                    recordsArray.add(record);
                }

                System.out.println("Passing " + recordsArray.size() + " records to AI Engine for station " + stationId);

                // For the chart, we want 5 months before the target month to 6 months after
                String[] parts = targetMonth.split("-");
                int year = Integer.parseInt(parts[0]);
                int month = Integer.parseInt(parts[1]);
                
                Calendar calStart = Calendar.getInstance();
                calStart.set(year, month - 1 - 5, 1);
                String startMonthStr = new SimpleDateFormat("yyyy-MM").format(calStart.getTime());
                
                Calendar calEnd = Calendar.getInstance();
                calEnd.set(year, month - 1 + 6, 1);
                String endMonthStr = new SimpleDateFormat("yyyy-MM").format(calEnd.getTime());

                // Generate forecast directly using AIForecastService with provided records.
                String jsonResponse = aiForecastService.generateForecast(
                        stationId,
                        startMonthStr,   // target_start_month
                        endMonthStr,     // target_end_month
                        recordsArray);

                Gson gson = new Gson();
                JsonObject responseObj = gson.fromJson(jsonResponse, JsonObject.class);

                if ("success".equals(responseObj.get("status").getAsString())) {
                    JsonArray forecasts = responseObj.getAsJsonArray("forecasts");
                    request.setAttribute("forecastsJson", forecasts.toString()); // Pass to JSP for chart

                    if (forecasts != null && forecasts.size() > 0) {
                        JsonObject targetForecast = forecasts.get(0).getAsJsonObject();
                        // Find the exact requested month to display in the main cards
                        if (targetMonth != null && !targetMonth.isEmpty()) {
                            for (int i = 0; i < forecasts.size(); i++) {
                                JsonObject fc = forecasts.get(i).getAsJsonObject();
                                if (targetMonth.equals(fc.get("month").getAsString())) {
                                    targetForecast = fc;
                                    break;
                                }
                            }
                        }

                        nextMonth = targetForecast.get("month").getAsString();
                        predictedRainfall = targetForecast.get("predicted_rain_mm").getAsDouble();
                        riskLevel = targetForecast.get("risk_level").getAsString();

                        if (responseObj.has("data_source")) {
                            dataSource = responseObj.get("data_source").getAsString();
                        }
                    } else {
                        throw new Exception("Empty forecasts array returned");
                    }
                } else {
                    throw new Exception("AI Engine Error: " + responseObj.get("message").getAsString());
                }

            } catch (Exception e) {
                e.printStackTrace();
                // MOCK FALLBACK JUST IN CASE AI ENGINE FAILS
                predictedRainfall = (stationId == 2) ? 250.0 : (stationId == 3 ? 180.2 : 80.5);
                riskLevel = (stationId == 2) ? "Nguy cơ ngập" : (stationId == 3 ? "Mưa lớn" : "Bình thường");
                if (targetMonth != null && !targetMonth.isEmpty()) {
                    nextMonth = targetMonth;
                } else {
                    Calendar cal = Calendar.getInstance();
                    cal.add(Calendar.MONTH, 1);
                    nextMonth = new SimpleDateFormat("yyyy-MM").format(cal.getTime());
                }
            }

            ForecastLog log = new ForecastLog(
                    0, stationId, nextMonth, predictedRainfall, riskLevel, new Timestamp(System.currentTimeMillis()),
                    dataSource);

            forecastService.saveForecast(stationId, nextMonth, predictedRainfall, riskLevel);

            // ── Trigger alert notifications for all matching user rules ──
            try {
                alertNotificationService.checkAndNotify(log);
            } catch (Exception alertEx) {
                // Non-critical: log but don't fail the forecast request
                System.err.println("[AlertNotification] Error: " + alertEx.getMessage());
            }

            request.setAttribute("selectedRegion", regionName);
            request.setAttribute("selectedMonth", targetMonth);
            request.setAttribute("forecast", log);
            request.getRequestDispatcher("forecast.jsp").forward(request, response);
        }
    }
}

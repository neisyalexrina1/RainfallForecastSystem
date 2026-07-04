package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.HashMap;
import java.util.Map;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

@WebServlet({ "/DashboardServlet", "/dashboard" })
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            request.setAttribute("errorMessage", "Vui lòng đăng nhập để tiếp tục.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // Admin should never see the user dashboard — redirect to admin panel
        model.User currentUser = (model.User) session.getAttribute("user");
        if ("Admin".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect("AdminServlet?action=dashboard");
            return;
        }

        // Fetch User's Watched Stations
        dao.WatchedStationDAO watchedDAO = new dao.WatchedStationDAO();
        java.util.List<model.WatchedStation> watchedList = watchedDAO.getWatchedStationsByUser(currentUser.getUserID());
        java.util.List<Integer> watchedIds = new java.util.ArrayList<>();
        for (model.WatchedStation ws : watchedList) {
            watchedIds.add(ws.getStationID());
        }
        request.setAttribute("watchedStationIds", watchedIds);

        // Process Historical Data if requested or for main dashboard charts
        String basePath = getServletContext().getRealPath("/") + "../../";

        try {
            dao.RainfallDataDAO dao = new dao.RainfallDataDAO();

            int currentYear = java.time.Year.now().getValue();
            int startYear = currentYear - 4; // Last 5 years including current

            // 1. Fetch Yearly Aggregates
            // Query returns: Object[ yr, stationID, sum(rainfall) ]
            java.util.List<Object[]> yearlyList = dao.getYearlyAggregates(5);
            double[] hnYearly = { 0, 0, 0, 0, 0 }; // 5 years
            double[] dnYearly = { 0, 0, 0, 0, 0 };
            double[] hcmYearly = { 0, 0, 0, 0, 0 };

            for (Object[] row : yearlyList) {
                int yr = ((Number) row[0]).intValue();
                int stationId = ((Number) row[1]).intValue();
                double sum = ((Number) row[2]).doubleValue();

                int idx = yr - startYear;
                if (idx >= 0 && idx < 5) {
                    if (stationId == 1)
                        hnYearly[idx] = sum;
                    else if (stationId == 2)
                        dnYearly[idx] = sum;
                    else if (stationId == 3)
                        hcmYearly[idx] = sum;
                }
            }

            Integer latestYearWithData = dao.getLatestYearWithData();
            int displayYear = (latestYearWithData != null) ? latestYearWithData : currentYear;

            // 2. Fetch Monthly Aggregates for displayYear (to avoid empty bar charts)
            // Query returns: Object[ mo, stationID, sum(rainfall) ]
            java.util.List<Object[]> monthlyList = dao.getMonthlyAggregates(displayYear);
            double[] hnMonthly = new double[12];
            double[] dnMonthly = new double[12];
            double[] hcmMonthly = new double[12];

            for (Object[] row : monthlyList) {
                int mo = ((Number) row[0]).intValue() - 1; // 0-based index
                int stationId = ((Number) row[1]).intValue();
                double sum = ((Number) row[2]).doubleValue();

                if (mo >= 0 && mo < 12) {
                    if (stationId == 1)
                        hnMonthly[mo] = sum;
                    else if (stationId == 2)
                        dnMonthly[mo] = sum;
                    else if (stationId == 3)
                        hcmMonthly[mo] = sum;
                }
            }

            request.setAttribute("yearlyLabels", String.format("['%d', '%d', '%d', '%d', '%d']", 
                    startYear, startYear+1, startYear+2, startYear+3, startYear+4));
            request.setAttribute("monthlyLabels",
                    "['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']");

            request.setAttribute("hnYearly", arrayToString(hnYearly));
            request.setAttribute("dnYearly", arrayToString(dnYearly));
            request.setAttribute("hcmYearly", arrayToString(hcmYearly));

            request.setAttribute("hnMonthly", arrayToString(hnMonthly));
            request.setAttribute("dnMonthly", arrayToString(dnMonthly));
            request.setAttribute("hcmMonthly", arrayToString(hcmMonthly));

            // ── KPI 1: Total Rainfall Current Year ──────────────────────────
            double totalRainfallCurrentYear = 0;
            for (double v : hnMonthly) totalRainfallCurrentYear += v;
            for (double v : dnMonthly) totalRainfallCurrentYear += v;
            for (double v : hcmMonthly) totalRainfallCurrentYear += v;
            request.setAttribute("totalRainfall", String.format("%.0f", totalRainfallCurrentYear));

            // ── KPI 2: YoY % change ─────────────────────────────────────────
            // Use displayYear-based index so we compare the right years
            int currIdx = displayYear - startYear;   // e.g. 2025-2022 = 3
            int prevIdx = currIdx - 1;               // e.g. 2 = year 2024
            double totalCurrYear = (currIdx >= 0 && currIdx < 5)
                ? hnYearly[currIdx] + dnYearly[currIdx] + hcmYearly[currIdx] : 0;
            if (totalCurrYear == 0) totalCurrYear = totalRainfallCurrentYear; // fallback to monthly sum
            double totalPrevYear = (prevIdx >= 0 && prevIdx < 5)
                ? hnYearly[prevIdx] + dnYearly[prevIdx] + hcmYearly[prevIdx] : 0;
            if (totalPrevYear == 0) {
                // Directly query prev year from DB as fallback
                java.util.List<Object[]> prevML = dao.getMonthlyAggregates(displayYear - 1);
                for (Object[] r : prevML) totalPrevYear += ((Number) r[2]).doubleValue();
            }
            String yoyLabel;
            if (totalPrevYear > 0) {
                double pct = (totalCurrYear - totalPrevYear) / totalPrevYear * 100.0;
                yoyLabel = pct >= 0
                    ? String.format("+%.1f%% so v\u1edbi n\u0103m tr\u01b0\u1edbc", pct)
                    : String.format("%.1f%% so v\u1edbi n\u0103m tr\u01b0\u1edbc", pct);
            } else {
                yoyLabel = "Ch\u01b0a c\u00f3 d\u1eef li\u1ec7u n\u0103m tr\u01b0\u1edbc";
            }
            boolean yoyPositive = totalPrevYear <= 0 || totalCurrYear >= totalPrevYear;
            request.setAttribute("yoyLabel", yoyLabel);
            request.setAttribute("yoyPositive", yoyPositive);

            // ── KPI 3: Wettest Region ────────────────────────────────────────
            // Find which station had most rainfall in displayYear using all stations from DB
            dao.StationDAO stationDAO2 = new dao.StationDAO();
            java.util.List<model.Station> allStations = stationDAO2.getAllStations();

            // Build map stationId -> totalMonthly for displayYear
            java.util.Map<Integer, Double> stationTotals = new java.util.LinkedHashMap<>();
            java.util.Map<Integer, String> stationNames  = new java.util.LinkedHashMap<>();
            for (model.Station s : allStations) {
                stationTotals.put(s.getStationID(), 0.0);
                stationNames.put(s.getStationID(), s.getStationName());
            }
            for (Object[] row : monthlyList) {
                int sid  = ((Number) row[1]).intValue();
                double v = ((Number) row[2]).doubleValue();
                if (stationTotals.containsKey(sid)) stationTotals.put(sid, stationTotals.get(sid) + v);
            }
            int    wettestId   = -1;
            double wettestTotal = -1;
            for (java.util.Map.Entry<Integer, Double> e : stationTotals.entrySet()) {
                if (e.getValue() > wettestTotal) { wettestTotal = e.getValue(); wettestId = e.getKey(); }
            }
            String wettestRegion = wettestId > 0 ? stationNames.getOrDefault(wettestId, "N/A") : "N/A";
            request.setAttribute("wettestRegion", wettestRegion);

            // ── KPI 4: Rain season label based on current month & wettest ────
            int currentMonth = java.time.LocalDate.now().getMonthValue();
            // Find the peak month across all stations combined
            double[] combinedMonthly = new double[12];
            for (Object[] row : monthlyList) {
                int mo = ((Number) row[0]).intValue() - 1;
                double v = ((Number) row[2]).doubleValue();
                if (mo >= 0 && mo < 12) combinedMonthly[mo] += v;
            }
            int peakMonth = 0;
            for (int i = 1; i < 12; i++) { if (combinedMonthly[i] > combinedMonthly[peakMonth]) peakMonth = i; }

            String seasonLabel;
            boolean seasonWarning;
            int diff = (peakMonth - (currentMonth - 1) + 12) % 12;
            if (diff == 0) {
                seasonLabel = "\u0110\u1ec9nh m\u00f9a m\u01b0a"; seasonWarning = true;
            } else if (diff <= 2) {
                seasonLabel = "M\u00f9a m\u01b0a \u0111\u1ec9nh \u0111i\u1ec3m s\u1eafp t\u1edbi"; seasonWarning = true;
            } else if (diff >= 10) {
                seasonLabel = "V\u1eeba qua m\u00f9a m\u01b0a c\u1ef1c \u0111i\u1ec3m"; seasonWarning = false;
            } else {
                seasonLabel = "M\u00f9a kh\u00f4 t\u01b0\u01a1ng \u0111\u1ed1i"; seasonWarning = false;
            }
            request.setAttribute("seasonLabel", seasonLabel);
            request.setAttribute("seasonWarning", seasonWarning);
            request.setAttribute("displayYear", displayYear);

            // ── Real-time Weather Integration (Open-Meteo, Keyless) ─────────
            request.setAttribute("hnWeather", fetchWeather("Hanoi", ""));
            request.setAttribute("dnWeather", fetchWeather("Da Nang", ""));
            request.setAttribute("hcmWeather", fetchWeather("Ho Chi Minh City", ""));


            // 3. Fetch Stations List
            if ("true".equals(request.getParameter("stations"))) {
                dao.StationDAO stationDAO = new dao.StationDAO();
                java.util.List<model.Station> stations = stationDAO.getAllStations();
                
                // Fetch user's watched stations
                java.util.Set<Integer> watchedStationIds = new java.util.HashSet<>();
                model.User sessionUser = (model.User) request.getSession().getAttribute("user");
                if (sessionUser != null) {
                    dao.WatchedStationDAO localWatchedDAO = new dao.WatchedStationDAO();
                    java.util.List<model.WatchedStation> watched = localWatchedDAO.getWatchedStationsByUser(sessionUser.getUserID());
                    for (model.WatchedStation w : watched) {
                        watchedStationIds.add(w.getStationID());
                    }
                }
                
                // Sort so watched stations are at the top
                stations.sort((a, b) -> {
                    boolean aWatched = watchedStationIds.contains(a.getStationID());
                    boolean bWatched = watchedStationIds.contains(b.getStationID());
                    if (aWatched && !bWatched) return -1;
                    if (!aWatched && bWatched) return 1;
                    return Integer.compare(a.getStationID(), b.getStationID());
                });

                request.setAttribute("stationList", stations);
                request.setAttribute("watchedStationIds", watchedStationIds);
            }

            // 4. Fetch History Table
            if ("true".equals(request.getParameter("history"))) {
                String startDateInput = request.getParameter("historyStartDate");
                String endDateInput = request.getParameter("historyEndDate");
                String stationStr = request.getParameter("historyStationId");

                Integer stationId = (stationStr != null && !stationStr.isEmpty()) ? Integer.parseInt(stationStr) : null;

                String startDateStr = (startDateInput != null && !startDateInput.isEmpty()) ? startDateInput : (currentYear - 1) + "-01-01";
                String endDateStr = (endDateInput != null && !endDateInput.isEmpty()) ? endDateInput : currentYear + "-12-31";

                request.setAttribute("selectedHistoryStartDate", startDateInput != null ? startDateInput : "");
                request.setAttribute("selectedHistoryEndDate", endDateInput != null ? endDateInput : "");
                request.setAttribute("selectedHistoryStationId", stationStr != null ? stationStr : "");

                java.sql.Date startDate = java.sql.Date.valueOf(startDateStr);
                java.sql.Date endDate = java.sql.Date.valueOf(endDateStr);

                // Fetch data
                java.util.List<Object[]> dailyList = dao.getDailyData(startDate, endDate);
                java.util.TreeMap<String, double[]> dailyMap = new java.util.TreeMap<>(java.util.Collections.reverseOrder());

                for (Object[] row : dailyList) {
                    String dt = row[0].toString();
                    int st = ((Number) row[1]).intValue();
                    double prcp = ((Number) row[2]).doubleValue();

                    // If a specific station is filtered, skip others
                    if (stationId != null && st != stationId) continue;

                    double[] arr = dailyMap.computeIfAbsent(dt, k -> new double[] { -1.0, -1.0, -1.0 });
                    if (st == 1) arr[0] = prcp;
                    else if (st == 2) arr[1] = prcp;
                    else if (st == 3) arr[2] = prcp;
                }

                StringBuilder json = new StringBuilder("[");
                for (Map.Entry<String, double[]> entry : dailyMap.entrySet()) {
                    json.append(String.format(java.util.Locale.US,
                            "{\"date\":\"%s\", \"hn\":%.1f, \"dn\":%.1f, \"hcm\":%.1f},",
                            entry.getKey(), entry.getValue()[0], entry.getValue()[1], entry.getValue()[2]));
                }
                if (json.length() > 1) json.setLength(json.length() - 1);
                json.append("]");

                request.setAttribute("dailyJson", json.toString());
            }

        } catch (Exception e) {
            e.printStackTrace();
            System.out.println("Error reading DB: " + e.getMessage());
        }

        request.getRequestDispatcher("dashboard.jsp").forward(request, response);
    }

    private String arrayToString(double[] arr) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < arr.length; i++) {
            sb.append(String.format(java.util.Locale.US, "%.1f", arr[i]));
            if (i < arr.length - 1)
                sb.append(",");
        }
        sb.append("]");
        return sb.toString();
    }

    private String fetchWeather(String city, String dummyKey) {
        double lat = 0, lon = 0;
        if (city.contains("Hanoi")) { lat = 21.0285; lon = 105.8542; }
        else if (city.contains("Da Nang")) { lat = 16.0471; lon = 108.2062; }
        else if (city.contains("Ho Chi Minh")) { lat = 10.8231; lon = 106.6297; }

        try {
            // Open-Meteo API: No key required
            String urlString = String.format(java.util.Locale.US, 
                "https://api.open-meteo.com/v1/forecast?latitude=%.4f&longitude=%.4f&current=temperature_2m,weather_code", 
                lat, lon);
            
            URL url = new URL(urlString);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(5000);
            conn.setReadTimeout(5000);

            if (conn.getResponseCode() == 200) {
                BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream(), "UTF-8"));
                StringBuilder response = new StringBuilder();
                String line;
                while ((line = reader.readLine()) != null) response.append(line);
                reader.close();

                JsonObject json = JsonParser.parseString(response.toString()).getAsJsonObject();
                JsonObject current = json.getAsJsonObject("current");
                double temp = current.get("temperature_2m").getAsDouble();
                int code = current.get("weather_code").getAsInt();
                
                String desc = mapWmoCodeToVietnamese(code);
                return String.format(java.util.Locale.US, "%.1f°C, %s", temp, desc);
            }
        } catch (Exception e) {
            System.err.println("Open-Meteo API failed for " + city + ": " + e.getMessage());
        }
        
        // Fallback mock data
        if (city.contains("Hanoi")) return "22.5°C, Vài cơn mây";
        if (city.contains("Da Nang")) return "28.0°C, Có mưa dông";
        return "32.5°C, Nắng nóng oi bức";
    }

    private String mapWmoCodeToVietnamese(int code) {
        switch (code) {
            case 0: return "Trời quang";
            case 1: case 2: case 3: return "Mây rải rác";
            case 45: case 48: return "Có sương mù";
            case 51: case 53: case 55: return "Mưa phùn nhẹ";
            case 61: case 63: case 65: return "Có mưa";
            case 71: case 73: case 75: return "Có tuyết rơi";
            case 80: case 81: case 82: return "Mưa rào xối xả";
            case 95: case 96: case 99: return "Có dông mạnh";
            default: return "Thời tiết ổn định";
        }
    }
}

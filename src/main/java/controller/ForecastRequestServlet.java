package controller;

import dao.ForecastRequestDAO;
import dao.StationDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.ForecastRequest;
import model.User;
import service.AIForecastService;

import java.io.IOException;
import java.util.List;

/**
 * ForecastRequestServlet — Module 7 (Order Workflow).
 * GET /requests → My Requests page (user)
 * GET /admin/requests → Queue page (admin only — handled by AdminServlet too)
 * POST /requests?action=cancel → user cancels PENDING request
 * POST /admin/requests?action=advance → admin advances status + optionally
 * calls AI
 */
@WebServlet({ "/requests", "/admin/requests" })
public class ForecastRequestServlet extends HttpServlet {

    private final ForecastRequestDAO reqDAO = new ForecastRequestDAO();
    private final AIForecastService aiService = new AIForecastService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        String path = req.getServletPath();
        String action = req.getParameter("action");

        // Handle view result AJAX request
        if ("viewResult".equals(action)) {
            try {
                int reqId = Integer.parseInt(req.getParameter("id"));
                ForecastRequest fr = reqDAO.findById(reqId);
                
                // Security check: only allow the owner or admin to view
                if (fr == null) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy yêu cầu.");
                    return;
                }
                if (fr.getUserID() != user.getUserID() && !"Admin".equals(user.getRole())) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền xem báo cáo này.");
                    return;
                }
                
                resp.setContentType("text/plain;charset=UTF-8");
                String result = fr.getResultJSON();
                if (result == null || result.trim().isEmpty()) {
                    resp.getWriter().write("Không có dữ liệu báo cáo.");
                } else {
                    resp.getWriter().write(result);
                }
            } catch (Exception e) {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "ID yêu cầu không hợp lệ.");
            }
            return;
        }

        if ("/admin/requests".equals(path)) {
            // Admin queue view
            List<ForecastRequest> queue = reqDAO.getQueue();
            List<ForecastRequest> all = reqDAO.getAll();
            req.setAttribute("queue", queue);
            req.setAttribute("allRequests", all);
            req.setAttribute("pendingCount", reqDAO.countPending());
            req.getRequestDispatcher("/admin_requests.jsp").forward(req, resp);
        } else {
            // User's own request history
            List<ForecastRequest> myRequests = reqDAO.getByUser(user.getUserID());
            req.setAttribute("myRequests", myRequests);
            req.getRequestDispatcher("/my_requests.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        User user = (User) req.getSession().getAttribute("user");

        if ("cancel".equals(action)) {
            int requestID = Integer.parseInt(req.getParameter("requestID"));
            reqDAO.cancel(requestID, "Cancelled by user");
            req.getSession().setAttribute("reqMsg", "Yêu cầu đã được huỷ.");
            if ("/admin/requests".equals(req.getServletPath())) {
                resp.sendRedirect(req.getContextPath() + "/admin/requests");
            } else {
                resp.sendRedirect(req.getContextPath() + "/requests");
            }

        } else if ("advance".equals(action)) {
            advanceRequest(req, resp);

        } else {
            resp.sendRedirect(req.getContextPath() + "/requests");
        }
    }

    private void advanceRequest(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        try {
            int requestID = Integer.parseInt(req.getParameter("requestID"));
            ForecastRequest fr = reqDAO.findById(requestID);
            if (fr == null) {
                resp.sendRedirect(req.getContextPath() + "/admin/requests");
                return;
            }

            String resultJSON = null;
            // When advancing to READY, call AI engine to generate the forecast
            if ("PROCESSING".equals(fr.getStatus())) {
                try {
                    // Fetch historical data based on the requested date range
                    dao.RainfallDataDAO rainfallDAO = new dao.RainfallDataDAO();
                    java.sql.Date start = fr.getFromDate();
                    java.sql.Date end = fr.getToDate();
                    java.util.List<model.RainfallData> histData = rainfallDAO.getFilteredRainfallData(fr.getStationID(), null, null);
                    
                    if (histData == null || histData.isEmpty()) {
                        throw new Exception("No historical data available for station " + fr.getStationID());
                    }
                    
                    com.google.gson.JsonArray recordsArray = new com.google.gson.JsonArray();
                    for (model.RainfallData rd : histData) {
                        com.google.gson.JsonObject record = new com.google.gson.JsonObject();
                        record.addProperty("date", rd.getMeasureDate().toString());
                        record.addProperty("rainfall_mm", rd.getRainfallMM());
                        recordsArray.add(record);
                    }

                    // For the user request, they wanted "23-12 -> 29/12", which implies daily data
                    // But our model uses monthly resampled data ("ME") and requires at least 2 months
                    // Passing the custom records array if there's enough data
                    
                    String targetStartMonth = null;
                    String targetEndMonth = null;
                    if (start != null && end != null) {
                        java.time.LocalDate localStart = start.toLocalDate();
                        java.time.LocalDate localEnd = end.toLocalDate();
                        targetStartMonth = String.format("%04d-%02d", localStart.getYear(), localStart.getMonthValue());
                        targetEndMonth = String.format("%04d-%02d", localEnd.getYear(), localEnd.getMonthValue());
                    }
                    
                    resultJSON = aiService.generateForecast(fr.getStationID(), targetStartMonth, targetEndMonth, recordsArray);
                } catch (Exception e) {
                    // AI unavailable — still advance but note the error
                    resultJSON = "{\"status\":\"error\",\"message\":\"AI engine unavailable: " + e.getMessage() + "\"}";
                }
            }

            reqDAO.advanceStatus(requestID, resultJSON);
            req.getSession().setAttribute("reqMsg", "Đã cập nhật trạng thái yêu cầu #" + requestID);
        } catch (Exception e) {
            req.getSession().setAttribute("reqErr", "Lỗi: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/admin/requests");
    }
}

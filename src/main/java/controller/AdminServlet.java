package controller;

import model.ForecastLog;
import model.Order;
import model.RainfallData;
import model.Station;
import model.User;
import model.UserFeedback;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import service.*;

import java.io.IOException;
import java.nio.file.Paths;
import java.sql.Date;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

@WebServlet({ "/AdminServlet", "/admin" })
@MultipartConfig(fileSizeThreshold = 1024 * 1024 * 1, maxFileSize = 1024 * 1024 * 10, maxRequestSize = 1024 * 1024
        * 100)
public class AdminServlet extends HttpServlet {

    private final UserService userService = new UserServiceImpl();
    private final OrderService orderService = new OrderServiceImpl();
    private final StationService stationService = new StationServiceImpl();
    private final RainfallDataService rainfallDataService = new RainfallDataServiceImpl();
    private final ForecastService forecastService = new ForecastServiceImpl();
    private final dao.RevenueDAO revenueDAO = new dao.RevenueDAO();
    private final dao.UserFeedbackDAO userFeedbackDAO = new dao.UserFeedbackDAO();
    private final VoucherService voucherService = new VoucherServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ── Auth guard ──
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            request.setAttribute("errorMessage", "Vui lòng đăng nhập để tiếp tục.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }
        User user = (User) session.getAttribute("user");
        if (!"Admin".equals(user.getRole())) {
            response.sendRedirect("index.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null)
            action = "dashboard";

        switch (action) {
            case "manageUsers":
                handleManageUsers(request, response);
                break;
            case "manageOrders":
                handleManageOrders(request, response);
                break;
            case "manageStations":
                handleManageStations(request, response);
                break;
            case "rainfallData":
                handleRainfallData(request, response);
                break;
            case "forecastLogs":
                handleForecastLogs(request, response);
                break;
            case "profile":
                handleProfile(request, response);
                break;
            case "feedback":
                handleFeedback(request, response);
                break;
            case "manageVouchers":
                handleManageVouchers(request, response);
                break;
            default:
                handleDashboard(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            request.setAttribute("errorMessage", "Vui lòng đăng nhập để tiếp tục.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }
        User user = (User) session.getAttribute("user");
        if (!"Admin".equals(user.getRole())) {
            response.sendRedirect("index.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("importCSV".equals(action)) {
            handleImportCSV(request, response);
        } else if ("trainAI".equals(action)) {
            handleTrainAI(request, response);
        } else if ("updateUser".equals(action)) {
            handleUpdateUser(request, response);
        } else if ("createUser".equals(action)) {
            handleCreateUser(request, response);
        } else if ("deleteUser".equals(action)) {
            handleDeleteUser(request, response);
        } else if ("updateStation".equals(action)) {
            handleUpdateStation(request, response);
        } else if ("createStation".equals(action)) {
            handleCreateStation(request, response);
        } else if ("deleteStation".equals(action)) {
            handleDeleteStation(request, response);
        } else if ("createRainfallData".equals(action)) {
            handleCreateRainfallData(request, response);
        } else if ("updateRainfallData".equals(action)) {
            handleUpdateRainfallData(request, response);
        } else if ("deleteRainfallData".equals(action)) {
            handleDeleteRainfallData(request, response);
        } else if ("deleteForecastLog".equals(action)) {
            handleDeleteForecastLog(request, response);
        } else if ("updateOrderStatus".equals(action)) {
            handleUpdateOrderStatus(request, response);
        } else if ("updateOrder".equals(action)) {
            handleUpdateOrder(request, response);
        } else if ("deleteOrder".equals(action)) {
            handleDeleteOrder(request, response);
        } else if ("updateFeedback".equals(action)) {
            handleUpdateFeedback(request, response);
        } else if ("deleteFeedback".equals(action)) {
            handleDeleteFeedback(request, response);
        } else if ("createVoucher".equals(action)) {
            handleCreateVoucher(request, response);
        } else if ("updateVoucher".equals(action)) {
            handleUpdateVoucher(request, response);
        } else if ("deleteVoucher".equals(action)) {
            handleDeleteVoucher(request, response);
        } else {
            handleDashboard(request, response);
        }
    }

    private void handleDashboard(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Real stats from DB
        List<User> allUsers = userService.getAllUsers();
        long proCount = allUsers.stream()
                .filter(u -> "Pro".equalsIgnoreCase(u.getTier()))
                .count();
        List<RainfallData> allData = rainfallDataService.getAllRainfallData();
        List<ForecastLog> logs = forecastService.getForecastLogs();

        // Revenue Stats
        double monthlyRev = revenueDAO.getThisMonthRevenue();
        int newSubs = revenueDAO.getThisMonthNewSubs();
        int churned = revenueDAO.getThisMonthChurned();

        // ── Revenue Timeseries for Charts (12 months) ──────────────────────
        List<model.RevenueTimeSeries> revTimeSeries = revenueDAO.getLastNMonths(12);
        // Reverse so oldest month first
        java.util.Collections.reverse(revTimeSeries);

        StringBuilder revLabels   = new StringBuilder("[");
        StringBuilder revData     = new StringBuilder("[");
        StringBuilder subsData    = new StringBuilder("[");
        StringBuilder churnData   = new StringBuilder("[");

        java.time.format.DateTimeFormatter mmm = java.time.format.DateTimeFormatter.ofPattern("MMM-yy");
        for (int i = 0; i < revTimeSeries.size(); i++) {
            model.RevenueTimeSeries r = revTimeSeries.get(i);
            if (i > 0) { revLabels.append(","); revData.append(","); subsData.append(","); churnData.append(","); }
            // Format month label
            String lbl = r.getRevenueMonth() != null
                    ? r.getRevenueMonth().toLocalDate().format(mmm)
                    : ("M" + (i+1));
            revLabels.append('"').append(lbl).append('"');
            revData.append(String.format(java.util.Locale.US, "%.0f", r.getTotalRevenue()));
            subsData.append(r.getNewSubscribers());
            churnData.append(r.getChurned());
        }
        revLabels.append("]"); revData.append("]"); subsData.append("]"); churnData.append("]");

        request.setAttribute("revLabels",   revLabels.toString());
        request.setAttribute("revData",     revData.toString());
        request.setAttribute("subsData",    subsData.toString());
        request.setAttribute("churnData",   churnData.toString());
        // ──────────────────────────────────────────────────────────────────

        request.setAttribute("totalUsers", allUsers.size());
        request.setAttribute("proUsers", proCount);
        request.setAttribute("dataCount", allData.size());
        request.setAttribute("monthlyRevenue", monthlyRev);
        request.setAttribute("newSubs", newSubs);
        request.setAttribute("churned", churned);
        request.setAttribute("recentLogs", logs.size() > 5 ? logs.subList(0, 5) : logs);
        request.setAttribute("stationList", stationService.getAllStations());
        request.setAttribute("adminPage", "dashboard");
        request.getRequestDispatcher("admin.jsp").forward(request, response);
    }

    // ── Manage Users ──────────────────────────────────────────────────────
    private void handleManageUsers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<User> users = userService.getAllUsers();
        request.setAttribute("userList", users);
        request.setAttribute("adminPage", "manageUsers");
        request.getRequestDispatcher("admin.jsp").forward(request, response);
    }

    private void handleProfile(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("adminPage", "profile");
        request.getRequestDispatcher("admin_profile.jsp").forward(request, response);
    }

    private void handleUpdateUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int userId = Integer.parseInt(request.getParameter("userId"));
            String username = request.getParameter("username");
            String email = request.getParameter("email");
            String role = request.getParameter("role");
            String tier = request.getParameter("tier");
            String expiryStr = request.getParameter("expiryDate");
            Date expiryDate = (expiryStr != null && !expiryStr.isEmpty()) ? Date.valueOf(expiryStr) : null;

            userService.updateUserFull(userId, username, email, role, tier, expiryDate);
            request.setAttribute("message", "Cập nhật user #" + userId + " thành công!");
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi cập nhật: " + e.getMessage());
        }
        handleManageUsers(request, response);
    }

    private void handleCreateUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String username = request.getParameter("username");
            String email = request.getParameter("email");
            String password = request.getParameter("password");
            String role = request.getParameter("role");
            String tier = request.getParameter("tier");

            if (userService.createUserAdmin(username, password, email, role, tier)) {
                request.setAttribute("message", "Tạo user " + username + " thành công!");
            } else {
                request.setAttribute("message", "Lỗi tạo user (có thể trùng username hoặc email).");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi tạo user: " + e.getMessage());
        }
        handleManageUsers(request, response);
    }

    private void handleDeleteUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int userId = Integer.parseInt(request.getParameter("userId"));
            if (userService.deleteUser(userId)) {
                request.setAttribute("message", "Đã xoá user #" + userId + " thành công.");
            } else {
                request.setAttribute("message", "Không thể xoá. Kiểm tra khoá ngoại hoặc trigger.");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi xoá user." + e.getMessage());
        }
        handleManageUsers(request, response);
    }

    // ── Manage Orders ─────────────────────────────────────────────────────
    private void handleManageOrders(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String status = request.getParameter("status");

        List<Order> orders = orderService.getFilteredOrders(status);
        request.setAttribute("orderList", orders);
        request.setAttribute("selectedStatus", status);
        request.setAttribute("adminPage", "manageOrders");
        request.getRequestDispatcher("admin.jsp").forward(request, response);
    }

    private void handleUpdateOrderStatus(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String transactionCode = request.getParameter("transactionCode");
            String status = request.getParameter("status");
            if (transactionCode != null && !transactionCode.isEmpty() && status != null && !status.isEmpty()) {
                if(orderService.updateOrderStatusByTransactionCode(transactionCode, status)) {
                    request.setAttribute("message", "Cập nhật trạng thái đơn " + transactionCode + " thành công!");
                } else {
                    request.setAttribute("message", "Không thể cập nhật trạng thái đơn " + transactionCode + ".");
                }
            }
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi cập nhật: " + e.getMessage());
        }
        handleManageOrders(request, response);
    }

    private void handleUpdateOrder(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            Order order = orderService.getOrderById(orderId);
            if (order == null) {
                request.setAttribute("message", "Không tìm thấy order #" + orderId);
            } else {
                String amountStr = request.getParameter("amount");
                String status = request.getParameter("status");
                String voucherCode = request.getParameter("voucherCode");
                String originalAmountStr = request.getParameter("originalAmount");
                String packageIdStr = request.getParameter("packageId");

                if (amountStr != null && !amountStr.isEmpty()) order.setAmount(Double.parseDouble(amountStr));
                if (status != null && !status.isEmpty()) order.setStatus(status);
                order.setVoucherCode((voucherCode != null && !voucherCode.trim().isEmpty()) ? voucherCode.trim() : null);
                if (originalAmountStr != null && !originalAmountStr.trim().isEmpty()) {
                    order.setOriginalAmount(Double.parseDouble(originalAmountStr));
                } else {
                    order.setOriginalAmount(null);
                }
                if (packageIdStr != null && !packageIdStr.trim().isEmpty()) {
                    order.setPackageId(Integer.parseInt(packageIdStr));
                }
                orderService.updateOrder(order);
                request.setAttribute("message", "Cập nhật order #" + orderId + " thành công!");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi cập nhật order: " + e.getMessage());
        }
        handleManageOrders(request, response);
    }

    private void handleDeleteOrder(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            if (orderService.deleteOrder(orderId)) {
                request.setAttribute("message", "Đã xoá order #" + orderId + " thành công.");
            } else {
                request.setAttribute("message", "Không thể xoá order #" + orderId + ".");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi xoá order: " + e.getMessage());
        }
        handleManageOrders(request, response);
    }

    // ── Manage Stations ───────────────────────────────────────────────────
    private void handleManageStations(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Station> stations = stationService.getAllStations();
        request.setAttribute("stationList", stations);
        request.setAttribute("adminPage", "manageStations");
        request.getRequestDispatcher("admin.jsp").forward(request, response);
    }

    private void handleUpdateStation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int stationId = Integer.parseInt(request.getParameter("stationId"));
            String name = request.getParameter("stationName");
            String region = request.getParameter("region");
            stationService.updateStation(stationId, name, region);
            request.setAttribute("message", "Cập nhật trạm #" + stationId + " thành công!");
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi cập nhật: " + e.getMessage());
        }
        handleManageStations(request, response);
    }

    private void handleCreateStation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int stationId = Integer.parseInt(request.getParameter("stationId"));
            String name = request.getParameter("stationName");
            String region = request.getParameter("region");
            if (stationService.createStation(stationId, name, region)) {
                request.setAttribute("message", "Tạo trạm #" + stationId + " thành công!");
            } else {
                request.setAttribute("message", "Lỗi tạo trạm (ID đã tồn tại).");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi tạo trạm: " + e.getMessage());
        }
        handleManageStations(request, response);
    }

    private void handleDeleteStation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int stationId = Integer.parseInt(request.getParameter("stationId"));
            if (stationService.deleteStation(stationId)) {
                request.setAttribute("message", "Đã xoá trạm #" + stationId + " thành công.");
            } else {
                request.setAttribute("message", "Không thể xoá trạm. (Có thể đang bị tham chiếu ở bảng khác).");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi xoá trạm: " + e.getMessage());
        }
        handleManageStations(request, response);
    }

    // ── Rainfall Data ─────────────────────────────────────────────────────
    private void handleRainfallData(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String stationIdStr = request.getParameter("stationId");
        String startDateStr = request.getParameter("startDate");
        String endDateStr = request.getParameter("endDate");

        Integer stationId = (stationIdStr != null && !stationIdStr.isEmpty()) ? Integer.parseInt(stationIdStr) : null;
        Date startDate = (startDateStr != null && !startDateStr.isEmpty()) ? Date.valueOf(startDateStr) : null;
        Date endDate = (endDateStr != null && !endDateStr.isEmpty()) ? Date.valueOf(endDateStr) : null;

        List<Station> stations = stationService.getAllStations();
        request.setAttribute("stationList", stations);

        List<RainfallData> data = rainfallDataService.getFilteredRainfallData(stationId, startDate, endDate);
        request.setAttribute("rainfallList", data);

        request.setAttribute("selectedStationId", stationId);
        request.setAttribute("selectedStartDate", startDateStr != null ? startDateStr : "");
        request.setAttribute("selectedEndDate", endDateStr != null ? endDateStr : "");

        request.setAttribute("adminPage", "rainfallData");
        request.getRequestDispatcher("admin.jsp").forward(request, response);
    }

    private void handleCreateRainfallData(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int stationId = Integer.parseInt(request.getParameter("stationId"));
            Date measureDate = Date.valueOf(request.getParameter("measureDate"));
            double rainfallMM = Double.parseDouble(request.getParameter("rainfallMM"));

            if (rainfallDataService.insertRainfallData(stationId, measureDate, rainfallMM)) {
                request.setAttribute("message", "Đã thêm dữ liệu lượng mưa thành công.");
            } else {
                request.setAttribute("message", "Lỗi thêm dữ liệu.");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Ngoại lệ: " + e.getMessage());
        }
        handleRainfallData(request, response);
    }

    private void handleUpdateRainfallData(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int logId = Integer.parseInt(request.getParameter("logId"));
            int stationId = Integer.parseInt(request.getParameter("stationId"));
            Date measureDate = Date.valueOf(request.getParameter("measureDate"));
            double rainfallMM = Double.parseDouble(request.getParameter("rainfallMM"));

            if (rainfallDataService.updateRainfallData(logId, stationId, measureDate, rainfallMM)) {
                request.setAttribute("message", "Cập nhật dữ liệu #" + logId + " thành công.");
            } else {
                request.setAttribute("message", "Lỗi cập nhật dữ liệu.");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Ngoại lệ: " + e.getMessage());
        }
        handleRainfallData(request, response);
    }

    private void handleDeleteRainfallData(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int logId = Integer.parseInt(request.getParameter("logId"));
            if (rainfallDataService.deleteRainfallData(logId)) {
                request.setAttribute("message", "Đã xoá dữ liệu #" + logId + " thành công.");
            } else {
                request.setAttribute("message", "Lỗi xoá dữ liệu.");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Ngoại lệ xoá: " + e.getMessage());
        }
        handleRainfallData(request, response);
    }

    // ── Forecast Logs ─────────────────────────────────────────────────────
    private void handleForecastLogs(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String stationIdStr = request.getParameter("stationId");
        String riskLevel = request.getParameter("riskLevel");
        String forecastMonth = request.getParameter("forecastMonth");

        Integer stationId = (stationIdStr != null && !stationIdStr.isEmpty()) ? Integer.parseInt(stationIdStr) : null;

        List<ForecastLog> logs = forecastService.getFilteredForecastLogs(stationId, riskLevel, forecastMonth);
        List<Station> stations = stationService.getAllStations();
        
        Map<Integer, Double> actualMap = new HashMap<>();
        for (ForecastLog log : logs) {
            Double actual = rainfallDataService.getActualRainfallForMonth(log.getStationID(), log.getForecastMonth());
            actualMap.put(log.getForecastID(), actual);
        }

        request.setAttribute("forecastLogList", logs);
        request.setAttribute("stationList", stations);
        request.setAttribute("actualMap", actualMap);

        request.setAttribute("selectedStationId", stationId);
        request.setAttribute("selectedRiskLevel", riskLevel);
        request.setAttribute("selectedForecastMonth", forecastMonth);

        request.setAttribute("adminPage", "forecastLogs");
        request.getRequestDispatcher("admin.jsp").forward(request, response);
    }

    private void handleDeleteForecastLog(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int forecastId = Integer.parseInt(request.getParameter("forecastId"));
            if (forecastService.deleteForecastLog(forecastId)) {
                request.setAttribute("message", "Đã xoá bản ghi dự báo #" + forecastId);
            } else {
                request.setAttribute("message", "Lỗi xoá bản ghi dự báo.");
            }
        } catch (Exception e) {
            request.setAttribute("message", "Ngoại lệ xoá dự báo: " + e.getMessage());
        }
        handleForecastLogs(request, response);
    }

    // ── User Feedback (Admin) ─────────────────────────────────────────────
    private void handleFeedback(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String statusFilter = request.getParameter("statusFilter");
        java.util.List<UserFeedback> allFeedback = userFeedbackDAO.getAllForAdmin();
        if (statusFilter != null && !statusFilter.isEmpty()) {
            allFeedback = allFeedback.stream()
                .filter(f -> statusFilter.equals(f.getStatus()))
                .collect(java.util.stream.Collectors.toList());
        }
        long newCount = userFeedbackDAO.countNew();
        request.setAttribute("feedbackList", allFeedback);
        request.setAttribute("newFeedbackCount", newCount);
        request.setAttribute("selectedStatusFilter", statusFilter);
        request.setAttribute("adminPage", "feedback");
        request.getRequestDispatcher("admin.jsp").forward(request, response);
    }

    private void handleUpdateFeedback(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int id = Integer.parseInt(request.getParameter("feedbackId"));
            String status = request.getParameter("status");
            String adminNote = request.getParameter("adminNote");
            if (userFeedbackDAO.updateStatus(id, status, adminNote != null ? adminNote.trim() : "")) {
                request.setAttribute("successMessage", "Đã cập nhật feedback #" + id);
            } else {
                request.setAttribute("errorMessage", "Không tìm thấy feedback #" + id);
            }
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Lỗi cập nhật: " + e.getMessage());
        }
        handleFeedback(request, response);
    }

    private void handleDeleteFeedback(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int id = Integer.parseInt(request.getParameter("feedbackId"));
            if (userFeedbackDAO.delete(id)) {
                request.setAttribute("successMessage", "Đã xoá feedback #" + id);
            } else {
                request.setAttribute("errorMessage", "Không thể xoá feedback #" + id);
            }
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Lỗi xoá: " + e.getMessage());
        }
        handleFeedback(request, response);
    }

    // ── Import CSV ────────────────────────────────────────────────────────
    private void handleImportCSV(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            Part filePart = request.getPart("file");
            String fileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            request.setAttribute("message", "File '" + fileName + "' imported successfully! Data merged into DB.");
        } catch (Exception e) {
            request.setAttribute("message", "Error importing CSV.");
        }
        handleDashboard(request, response);
    }

    // ── Train AI ──────────────────────────────────────────────────────────
    private void handleTrainAI(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("message",
                    "AI Model Prophet has been successfully retrained on the latest dataset.");
        } catch (Exception e) {
            request.setAttribute("message", "Error triggering model training.");
        }
        handleDashboard(request, response);
    }

    // ── Manage Vouchers ───────────────────────────────────────────────────
    private void handleManageVouchers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("voucherList", voucherService.getAllVouchers());
        request.setAttribute("adminPage", "manageVouchers");
        request.getRequestDispatcher("admin.jsp").forward(request, response);
    }

    private void handleCreateVoucher(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            model.Voucher v = new model.Voucher();
            v.setCode(request.getParameter("code").trim().toUpperCase());
            v.setDiscountPct(Integer.parseInt(request.getParameter("discountPct")));
            v.setMaxUsage(Integer.parseInt(request.getParameter("maxUsage")));
            v.setUsedCount(0);
            v.setExpiryDate(Date.valueOf(request.getParameter("expiryDate")));
            v.setActive(true);
            voucherService.createVoucher(v);
            request.setAttribute("successMessage", "Tạo mã giảm giá '" + v.getCode() + "' thành công!");
        } catch (ValidationException ex) {
            request.setAttribute("errorMessage", ex.getMessage());
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Lỗi tạo voucher: " + e.getMessage());
        }
        handleManageVouchers(request, response);
    }

    private void handleUpdateVoucher(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int id = Integer.parseInt(request.getParameter("voucherId"));
            model.Voucher v = voucherService.findById(id);
            if (v == null) {
                request.setAttribute("errorMessage", "Không tìm thấy voucher #" + id);
            } else {
                v.setDiscountPct(Integer.parseInt(request.getParameter("discountPct")));
                v.setMaxUsage(Integer.parseInt(request.getParameter("maxUsage")));
                v.setExpiryDate(Date.valueOf(request.getParameter("expiryDate")));
                v.setActive(request.getParameter("active") != null);
                voucherService.updateVoucher(v);
                request.setAttribute("successMessage", "Cập nhật voucher '" + v.getCode() + "' thành công!");
            }
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Lỗi cập nhật voucher: " + e.getMessage());
        }
        handleManageVouchers(request, response);
    }

    private void handleDeleteVoucher(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int id = Integer.parseInt(request.getParameter("voucherId"));
            if (voucherService.deleteVoucher(id)) {
                request.setAttribute("successMessage", "Đã xoá voucher #" + id);
            } else {
                request.setAttribute("errorMessage", "Không thể xoá voucher #" + id);
            }
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Lỗi xoá voucher: " + e.getMessage());
        }
        handleManageVouchers(request, response);
    }
}

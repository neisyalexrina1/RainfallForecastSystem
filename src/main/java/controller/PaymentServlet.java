package controller;

import model.Order;
import model.User;
import model.Voucher;
import model.ServicePackage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import service.EmailService;
import service.OrderService;
import service.OrderServiceImpl;
import service.UserService;
import service.UserServiceImpl;
import service.VoucherService;
import service.VoucherServiceImpl;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Date;
import java.util.Calendar;
import java.util.UUID;

/**
 * PaymentServlet – VNPay mock transfer (full DB integration)
 *
 * GET /PaymentServlet?packageId=2 → tạo Pending order trong DB → redirect
 * payment_vnpay.jsp
 * POST /PaymentServlet?action=confirm → xác nhận đơn → cập nhật DB → JSON
 * response
 */
@WebServlet("/PaymentServlet")
public class PaymentServlet extends HttpServlet {

    private final OrderService orderService = new OrderServiceImpl();
    private final UserService userService = new UserServiceImpl();
    private final EmailService emailService = new EmailService();
    private final VoucherService voucherService = new VoucherServiceImpl();
    private final dao.ServicePackageDAO servicePackageDAO = new dao.ServicePackageDAO();

    // ――― GET: Khởi tạo đơn hàng Pending trong DB ―――――――――――――――――――
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");

        // Admin should never access payment — redirect to admin dashboard
        if ("Admin".equalsIgnoreCase(user.getRole())) {
            response.sendRedirect("AdminServlet?action=dashboard");
            return;
        }

        // Nếu đã là Pro còn hạn thì không cần nạp nữa
        if ("Pro".equalsIgnoreCase(user.getTier())
                && user.getExpiryDate() != null
                && user.getExpiryDate().after(new java.util.Date())) {
            response.sendRedirect("DashboardServlet?info=already_pro");
            return;
        }

        String packageIdStr = request.getParameter("packageId");
        int packageId = 2; // mặc định Pro Monthly
        try {
            packageId = Integer.parseInt(packageIdStr);
        } catch (Exception ignored) {
        }

        // Đọc thông tin gói từ DB thay vì hardcode
        ServicePackage pkg = servicePackageDAO.getPackageById(packageId);
        if (pkg == null || pkg.getPrice() <= 0) {
            packageId = 2;
            pkg = servicePackageDAO.getPackageById(2);
        }
        double amount = pkg.getPrice();
        String packageName = pkg.getPackageName();

        // ── Xử lý voucher nếu có ──────────────────────────────────────
        String voucherCode = request.getParameter("voucherCode");
        double originalAmount = amount;
        int discountPct = 0;
        if (voucherCode != null && !voucherCode.trim().isEmpty()) {
            Voucher v = voucherService.validateVoucher(voucherCode);
            if (v != null) {
                discountPct = v.getDiscountPct();
                amount = voucherService.applyDiscount(originalAmount, discountPct);
            } else {
                voucherCode = null; // invalid voucher, ignore
            }
        }

        // Sinh mã nội dung chuyển khoản duy nhất
        String ref = "RA" + Calendar.getInstance().get(Calendar.YEAR)
                + UUID.randomUUID().toString().replace("-", "").substring(0, 8).toUpperCase();

        // Tạo đơn hàng Pending trong DB (with voucher info)
        try {
            boolean created = orderService.createPendingOrder(
                    user.getUserID(), amount, packageId, ref,
                    voucherCode, originalAmount);
            if (!created) {
                System.err.println("[PaymentServlet] Failed to create pending order for ref=" + ref);
            }
        } catch (Exception e) {
            System.err.println("[PaymentServlet] Error creating pending order: " + e.getMessage());
        }

        System.out.println("[PaymentServlet] doGet → ref=" + ref + ", pkg=" + packageId + ", user=" + user.getUserID());

        String redirectUrl = "payment_vnpay.jsp?ref=" + ref
                + "&pkg=" + packageId
                + "&name=" + java.net.URLEncoder.encode(packageName, "UTF-8")
                + "&amount=" + (long) amount;
        if (voucherCode != null) {
            redirectUrl += "&voucher=" + java.net.URLEncoder.encode(voucherCode, "UTF-8")
                    + "&originalAmount=" + (long) originalAmount
                    + "&discountPct=" + discountPct;
        }
        response.sendRedirect(redirectUrl);
    }

    // ――― POST: Xác nhận thanh toán ――――――――――――――――――――――――――――――――
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("confirm".equals(action)) {
            handleConfirm(request, response);
        } else if ("applyVoucher".equals(action)) {
            handleApplyVoucher(request, response);
        } else if ("removeVoucher".equals(action)) {
            handleRemoveVoucher(request, response);
        } else {
            // Backward compat: redirect về GET để tạo đơn hàng
            String packageId = request.getParameter("packageId");
            response.sendRedirect("PaymentServlet?packageId=" + (packageId != null ? packageId : "2"));
        }
    }

    /**
     * POST /PaymentServlet?action=applyVoucher
     * AJAX endpoint: validate voucher code and return discount info as JSON.
     */
    private void handleApplyVoucher(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String code = request.getParameter("voucherCode");
        String amountStr = request.getParameter("originalAmount");
        String ref = request.getParameter("ref");
        double originalAmount = 50000;
        try { originalAmount = Double.parseDouble(amountStr); } catch (Exception ignored) {}

        String error = voucherService.getValidationError(code);
        if (error != null) {
            out.print("{\"valid\":false,\"message\":\"" + error.replace("\"", "\\\"" ) + "\"}");
            return;
        }

        Voucher v = voucherService.validateVoucher(code);
        double newAmount = voucherService.applyDiscount(originalAmount, v.getDiscountPct());

        // Update order in DB immediately so pending record reflects discounted price
        if (ref != null && !ref.trim().isEmpty()) {
            try {
                Order order = orderService.getOrderByReference(ref);
                if (order != null) {
                    order.setVoucherCode(v.getCode());
                    order.setOriginalAmount(originalAmount);
                    order.setAmount(newAmount);
                    orderService.updateOrder(order);
                    System.out.println("[PaymentServlet] Pending order updated with voucher: " + v.getCode());
                }
            } catch (Exception e) {
                System.err.println("[PaymentServlet] Error updating pending order with voucher: " + e.getMessage());
            }
        }

        out.print("{\"valid\":true,\"discountPct\":" + v.getDiscountPct()
                + ",\"newAmount\":" + (long) newAmount
                + ",\"originalAmount\":" + (long) originalAmount
                + ",\"voucherCode\":\"" + v.getCode() + "\""
                + ",\"message\":\"Áp dụng mã giảm giá thành công! Giảm " + v.getDiscountPct() + "%\"}");
    }

    /**
     * POST /PaymentServlet?action=removeVoucher&ref=RA2026XXXXXX
     * Removes the applied voucher and reverts order to original price.
     */
    private void handleRemoveVoucher(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String ref = request.getParameter("ref");
        if (ref == null || ref.trim().isEmpty()) {
            out.print("{\"valid\":false,\"message\":\"Missing reference\"}");
            return;
        }

        try {
            Order order = orderService.getOrderByReference(ref);
            if (order != null && order.getOriginalAmount() != null) {
                double origAmt = order.getOriginalAmount();
                order.setAmount(origAmt);
                order.setVoucherCode(null);
                // Keep originalAmount — it always stores the base package price
                orderService.updateOrder(order);
                out.print("{\"valid\":true,\"amount\":" + (long) origAmt + "}");
                System.out.println("[PaymentServlet] Voucher removed, order reverted to " + origAmt);
            } else {
                out.print("{\"valid\":false,\"message\":\"Order not found\"}");
            }
        } catch (Exception e) {
            out.print("{\"valid\":false,\"message\":\"Error\"}");
            System.err.println("[PaymentServlet] Error removing voucher: " + e.getMessage());
        }
    }

    /**
     * POST /PaymentServlet?action=confirm&ref=RA2026XXXXXX
     * 
     * 1. Gọi confirmOrderByReference → cập nhật đơn hàng sang Completed trong DB
     * 2. Nâng tier user trong DB
     * 3. Cập nhật session
     * 4. Trả JSON {"result":"success"}
     */
    private void handleConfirm(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            out.print("{\"result\":\"not_logged_in\"}");
            return;
        }

        String ref = request.getParameter("ref");
        if (ref == null || ref.trim().isEmpty()) {
            out.print("{\"result\":\"error\",\"msg\":\"Missing reference\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        System.out.println("[PaymentServlet] handleConfirm → ref=" + ref + ", user=" + user.getUserID());

        try {
            String voucherCode = request.getParameter("voucherCode");
            Order order = orderService.getOrderByReference(ref);
            if (order != null) {
                if (voucherCode != null && !voucherCode.trim().isEmpty() && (order.getVoucherCode() == null || !order.getVoucherCode().equals(voucherCode))) {
                    Voucher v = voucherService.validateVoucher(voucherCode);
                    if (v != null) {
                        double originalAmt = order.getOriginalAmount() != null ? order.getOriginalAmount() : order.getAmount();
                        double newAmt = voucherService.applyDiscount(originalAmt, v.getDiscountPct());
                        order.setVoucherCode(voucherCode);
                        order.setOriginalAmount(originalAmt);
                        order.setAmount(newAmt);
                        orderService.updateOrder(order);
                        
                        voucherService.incrementUsage(voucherCode);
                        System.out.println("[PaymentServlet] Dynamic Voucher usage incremented: " + voucherCode);
                    }
                } else if (voucherCode != null && !voucherCode.trim().isEmpty()) {
                    voucherService.incrementUsage(voucherCode);
                    System.out.println("[PaymentServlet] Voucher usage incremented: " + voucherCode);
                }
            }

            // 1. Xác nhận đơn hàng trong DB (chuyển status sang Completed)
            String confirmResult = orderService.confirmOrderByReference(ref);
            System.out.println("[PaymentServlet] confirmOrderByReference result: " + confirmResult);

            // 2. Lấy thông tin đơn hàng để biết packageId (đọc duration từ DB)
            int durationMonths = 1; // mặc định
            try {
                order = orderService.getOrderByReference(ref);
                if (order != null) {
                    int pkgId = order.getPackageId();
                    // Fallback by amount if packageId missing
                    if (pkgId == 0) {
                        pkgId = (order.getAmount() >= 500000) ? 4 : (order.getAmount() >= 130000) ? 3 : 2;
                    }
                    ServicePackage confirmPkg = servicePackageDAO.getPackageById(pkgId);
                    durationMonths = (confirmPkg != null && confirmPkg.getDurationMonths() > 0)
                            ? confirmPkg.getDurationMonths() : 1;
                }
            } catch (Exception e) {
                System.err.println("[PaymentServlet] Error getting order info: " + e.getMessage());
                // Mặc định 1 tháng nếu không lấy được order
            }

            // 3. Nâng tier user trong DB
            Calendar cal = Calendar.getInstance();
            if (user.getExpiryDate() != null && user.getExpiryDate().after(new java.util.Date())) {
                cal.setTime(user.getExpiryDate());
            }
            cal.add(Calendar.MONTH, durationMonths);
            Date newExpiry = new Date(cal.getTimeInMillis());

            try {
                userService.updateUserTier(user.getUserID(), "Pro", newExpiry);
                System.out.println("[PaymentServlet] Updated user tier in DB → Pro, expiry=" + newExpiry);
            } catch (Exception e) {
                System.err.println("[PaymentServlet] Error updating user tier in DB: " + e.getMessage());
                // Vẫn cập nhật session dù DB tier update fail
            }

            // 4. Cập nhật session
            user.setTier("Pro");
            user.setExpiryDate(newExpiry);
            session.setAttribute("user", user);

            // Read package info from DB for email
            final int emailPkgId = (order != null) ? order.getPackageId() : 2;
            final ServicePackage emailPkg = servicePackageDAO.getPackageById(emailPkgId);
            final String finalRef = ref;
            final Date finalExpiry = newExpiry;
            final String uname = user.getUsername();
            final String uemail = user.getEmail();
            // Read actual amounts from confirmed order
            final Order confirmedOrder = orderService.getOrderByReference(ref);
            new Thread(() -> {
                try {
                    String pkgName = (emailPkg != null) ? emailPkg.getPackageName() : "Pro";
                    double fallbackAmt = (emailPkg != null) ? emailPkg.getPrice() : 50000;
                    double amt = confirmedOrder != null ? confirmedOrder.getAmount() : fallbackAmt;
                    Double origAmt = confirmedOrder != null ? confirmedOrder.getOriginalAmount() : null;
                    String vc = confirmedOrder != null ? confirmedOrder.getVoucherCode() : null;
                    emailService.sendPaymentReceipt(uemail, uname, pkgName, amt, finalRef, finalExpiry.toString(), origAmt, vc);
                    System.out.println("[PaymentServlet] Receipt email sent to " + uemail);
                } catch (Exception ex) {
                    System.err.println("[PaymentServlet] Failed to send receipt email: " + ex.getMessage());
                }
            }).start();

            out.print("{\"result\":\"success\",\"expiry\":\"" + newExpiry + "\"}");
            System.out.println("[PaymentServlet] Payment success → expiry=" + newExpiry);

        } catch (Exception e) {
            System.err.println("[PaymentServlet] Unexpected error in handleConfirm: " + e.getMessage());
            e.printStackTrace();

            Calendar cal = Calendar.getInstance();
            cal.add(Calendar.MONTH, 1);
            Date newExpiry = new Date(cal.getTimeInMillis());
            user.setTier("Pro");
            user.setExpiryDate(newExpiry);
            session.setAttribute("user", user);

            out.print("{\"result\":\"success\",\"expiry\":\"" + newExpiry + "\"}");
        }
    }
}

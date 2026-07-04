package controller;

import model.ForecastLog;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.List;
import java.util.ArrayList;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.google.gson.JsonSyntaxException;

import service.AIForecastService;
import service.EmailService;
import service.ForecastService;
import service.ForecastServiceImpl;
import service.GeminiApiService;
import service.OrderService;
import service.OrderServiceImpl;
import service.UserService;
import service.UserServiceImpl;
import service.WeatherService;
import dao.AlertRuleDAO;
import dao.RainfallDataDAO;
import dao.ReportCartDAO;
import dao.UserFeedbackDAO;
import dao.ServicePackageDAO;
import model.AlertRule;
import model.RainfallData;
import model.ReportCart;
import model.UserFeedback;
import model.Voucher;
import com.google.gson.Gson;
import com.google.gson.JsonArray;

@WebServlet("/ChatbotServlet")
public class ChatbotServlet extends HttpServlet {

    private final ForecastService forecastService = new ForecastServiceImpl();
    private final GeminiApiService geminiApiService = new GeminiApiService();
    private final AIForecastService aiForecastService = new AIForecastService();
    private final WeatherService weatherService = new WeatherService();
    private final service.VoucherService voucherService = new service.VoucherServiceImpl();
    private final ServicePackageDAO servicePackageDAO = new ServicePackageDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        model.User chatUser = (model.User) session.getAttribute("user");
        // All logged-in users can chat; tier controls AI behaviour
        String userTier = chatUser.getTier() != null ? chatUser.getTier() : "Free";
        if ("Admin".equals(chatUser.getRole()))
            userTier = "Admin";

        // null-safe message param
        String rawMessage = request.getParameter("message");
        if (rawMessage == null || rawMessage.trim().isEmpty()) {
            response.setContentType("text/html;charset=UTF-8");
            response.getWriter().print("Vui lòng nhập câu hỏi.");
            return;
        }
        String message = rawMessage;
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        // Retrieve or initialize conversation history from session
        @SuppressWarnings("unchecked")
        List<JsonObject> chatHistory = (List<JsonObject>) session.getAttribute("chatHistory");
        if (chatHistory == null) {
            chatHistory = new ArrayList<>();
            session.setAttribute("chatHistory", chatHistory);
        }

        try {
            // ── Build dynamic DB context ──────────────────────────────────────
            StringBuilder dbContext = new StringBuilder();
            // Packages (đọc từ DB)
            java.util.List<model.ServicePackage> pkgs = servicePackageDAO.getAllPackages();
            if (pkgs != null && !pkgs.isEmpty()) {
                dbContext.append("\nGÓI DỊCH VỤ HIỆN CÓ: ");
                for (model.ServicePackage p : pkgs) {
                    dbContext.append(String.format("[packageId=%d, tên='%s', thời hạn=%d tháng, giá=%,.0fđ] ",
                            p.getPackageID(), p.getPackageName(), p.getDurationMonths(), p.getPrice()));
                }
            }
            // Stations (đọc từ DB)
            try {
                dao.StationDAO stationDAO = new dao.StationDAO();
                java.util.List<model.Station> stations = stationDAO.getAllStations();
                if (stations != null && !stations.isEmpty()) {
                    dbContext.append("\nTRẠM QUAN TRẮC: ");
                    for (model.Station st : stations) {
                        dbContext.append(String.format("[stationId=%d, tên='%s', vùng='%s'] ",
                                st.getStationID(), st.getStationName(), st.getRegion()));
                    }
                }
            } catch (Exception ignored) {}
            // Vouchers chi tiết (đọc từ DB)
            java.util.List<model.Voucher> activeVouchers = voucherService.getAllVouchers();
            if (activeVouchers != null && !activeVouchers.isEmpty()) {
                java.util.List<model.Voucher> validVouchers = activeVouchers.stream()
                        .filter(model.Voucher::isValid).collect(java.util.stream.Collectors.toList());
                dbContext.append("\nVOUCHER ĐANG HOẠT ĐỘNG (" + validVouchers.size() + " mã): ");
                for (model.Voucher vc : validVouchers) {
                    dbContext.append(String.format("[mã='%s', giảm=%d%%, hạn='%s', đã dùng=%d/%d] ",
                            vc.getCode(), vc.getDiscountPct(),
                            vc.getExpiryDate() != null ? vc.getExpiryDate().toString() : "N/A",
                            vc.getUsedCount(), vc.getMaxUsage()));
                }
            }

            // Call Gemini API with tier-aware prompt + DB context
            String aiResponse = geminiApiService.generateResponse(chatHistory, message, userTier, dbContext.toString());

            // ── Parse AI response as JSON for function calling ────────────────
            // Fallback: extract JSON even if Gemini prepends/appends text
            String trimmed = aiResponse.trim();
            if (!trimmed.startsWith("{")) {
                // Try to find a JSON object somewhere inside the response
                java.util.regex.Matcher m = java.util.regex.Pattern
                        .compile("\\{[^{}]*\"action\"[^{}]*\\}")
                        .matcher(trimmed);
                if (m.find()) {
                    trimmed = m.group();
                }
            }
            if (trimmed.startsWith("{") && trimmed.contains("\"action\"")) {
                try {
                    JsonObject jsonAction = JsonParser.parseString(trimmed).getAsJsonObject();
                    String action = jsonAction.has("action") ? jsonAction.get("action").getAsString() : "";

                    // ── ACTION: forecast ─────────────────────────────────────
                    if ("forecast".equals(action)) {
                        int stationId = jsonAction.has("stationId") ? jsonAction.get("stationId").getAsInt() : -1;
                        String targetMonth = jsonAction.has("targetMonth") ? jsonAction.get("targetMonth").getAsString()
                                : "";

                        String regionName = "";
                        if (stationId == 1)
                            regionName = "Hà Nội";
                        else if (stationId == 2)
                            regionName = "Đà Nẵng";
                        else if (stationId == 3)
                            regionName = "TP. Hồ Chí Minh";

                        if (stationId != -1) {
                            ForecastLog log = generateForecast(stationId, regionName, targetMonth);
                            if (log != null) {
                                String advice;
                                String riskEmoji;
                                String riskColor;
                                String riskBg;
                                if ("Nguy cơ ngập".equals(log.getRiskLevel())) {
                                    advice = "⚠️ Cảnh báo ngập lụt! Hạn chế di chuyển vào vùng trũng thấp.";
                                    riskEmoji = "🚨";
                                    riskColor = "#dc2626";
                                    riskBg = "rgba(239,68,68,0.10)";
                                } else if ("Mưa lớn".equals(log.getRiskLevel())) {
                                    advice = "🌂 Nên mang theo áo mưa và ô khi ra ngoài.";
                                    riskEmoji = "🌧️";
                                    riskColor = "#b45309";
                                    riskBg = "rgba(245,158,11,0.10)";
                                } else {
                                    advice = "☀️ Thời tiết thuận lợi cho hoạt động ngoài trời.";
                                    riskEmoji = "🌤️";
                                    riskColor = "#059669";
                                    riskBg = "rgba(16,185,129,0.10)";
                                }
                                String dataSource = "historical".equals(log.getDataSource())
                                        ? "📂 Dữ liệu lịch sử thực tế"
                                        : "🤖 Dự báo AI (Prophet Model)";
                                String botReply = String.format(
                                        "<div style='font-family:inherit;'>" +
                                                "  <div style='font-weight:700;font-size:1rem;margin-bottom:10px;color:#1e293b;'>📊 Kết quả phân tích lượng mưa</div>"
                                                +
                                                "  <table style='width:100%%;border-collapse:collapse;font-size:0.88rem;'>"
                                                +
                                                "    <tr><td style='padding:5px 8px;color:#64748b;width:42%%;'>📍 Khu vực</td>"
                                                +
                                                "        <td style='padding:5px 8px;font-weight:600;color:#0f172a;'>%s</td></tr>"
                                                +
                                                "    <tr style='background:rgba(0,0,0,0.02);'>" +
                                                "        <td style='padding:5px 8px;color:#64748b;'>🗓️ Tháng</td>" +
                                                "        <td style='padding:5px 8px;font-weight:600;color:#0f172a;'>%s</td></tr>"
                                                +
                                                "    <tr><td style='padding:5px 8px;color:#64748b;'>💧 Lượng mưa</td>" +
                                                "        <td style='padding:5px 8px;font-weight:700;font-size:1.05rem;color:#0284c7;'>%.1f mm</td></tr>"
                                                +
                                                "    <tr style='background:rgba(0,0,0,0.02);'>" +
                                                "        <td style='padding:5px 8px;color:#64748b;'>%s Mức rủi ro</td>"
                                                +
                                                "        <td style='padding:5px 8px;'>" +
                                                "          <span style='background:%s;color:%s;padding:2px 10px;border-radius:999px;font-weight:600;font-size:0.85rem;'>%s</span>"
                                                +
                                                "        </td></tr>" +
                                                "    <tr><td style='padding:5px 8px;color:#64748b;'>🔬 Nguồn</td>" +
                                                "        <td style='padding:5px 8px;font-size:0.82rem;color:#475569;'>%s</td></tr>"
                                                +
                                                "  </table>" +
                                                "  <div style='margin-top:12px;padding:10px 12px;background:%s;border-radius:8px;font-size:0.87rem;color:%s;line-height:1.5;'>"
                                                +
                                                "    %s" +
                                                "  </div>" +
                                                "</div>",
                                        regionName, log.getForecastMonth(), log.getPredictedRainfall(),
                                        riskEmoji, riskBg, riskColor, log.getRiskLevel(),
                                        dataSource, riskBg, riskColor, advice);
                                out.print(botReply);
                                return;
                            } else {
                                out.print("Xin lỗi, quá trình tính toán dự báo cho " + regionName
                                        + " thất bại. Vui lòng thử lại.");
                                return;
                            }
                        }
                    }

                    // ── ACTION: initiate_payment ─────────────────────────────
                    if ("initiate_payment".equals(action)) {
                        int packageId = jsonAction.has("packageId") ? jsonAction.get("packageId").getAsInt() : 2;
                        // Check if a voucher was applied in chat session
                        String chatVoucher = (String) session.getAttribute("chatPendingVoucher");
                        String paymentHtml = handleInitiatePayment(chatUser, session, packageId);
                        if (chatVoucher != null && !chatVoucher.isEmpty()) {
                            paymentHtml = paymentHtml.replace("PaymentServlet?packageId=",
                                    "PaymentServlet?voucherCode=" + chatVoucher + "&packageId=");
                        }
                        out.print(paymentHtml);
                        return;
                    }

                    // ── ACTION: apply_voucher ────────────────────────────
                    if ("apply_voucher".equals(action)) {
                        String code = jsonAction.has("code") ? jsonAction.get("code").getAsString() : "";
                        Voucher v = voucherService.validateVoucher(code);
                        if (v != null) {
                            session.setAttribute("chatPendingVoucher", v.getCode());
                            // Show discount bill from DB packages
                            java.util.List<model.ServicePackage> dbPkgs = servicePackageDAO.getAllPackages();
                            StringBuilder bill = new StringBuilder();
                            bill.append("<div style='font-family:inherit;'>")
                                    .append("<div style='font-weight:700;font-size:1rem;margin-bottom:8px;color:#059669;'>")
                                    .append("\u2705 M\u00e3 gi\u1ea3m gi\u00e1 <b>").append(v.getCode())
                                    .append("</b> h\u1ee3p l\u1ec7! Gi\u1ea3m <b>").append(v.getDiscountPct())
                                    .append("%</b></div>")
                                    .append("<table style='width:100%;border-collapse:collapse;font-size:0.85rem;margin-top:6px;'>");
                            if (dbPkgs != null) {
                                for (model.ServicePackage pkg : dbPkgs) {
                                    double newPrice = voucherService.applyDiscount(pkg.getPrice(), v.getDiscountPct());
                                    bill.append("<tr style='border-bottom:1px solid #e2e8f0;'>")
                                            .append("<td style='padding:6px 8px;font-weight:600;'>")
                                            .append(pkg.getPackageName()).append("</td>")
                                            .append("<td style='padding:6px 8px;text-decoration:line-through;color:#94a3b8;'>")
                                            .append(String.format("%,.0f\u0111", pkg.getPrice())).append("</td>")
                                            .append("<td style='padding:6px 8px;font-weight:700;color:#059669;'>")
                                            .append(String.format("%,.0f\u0111", newPrice)).append("</td></tr>");
                                }
                            }
                            bill.append("</table>")
                                    .append("<div style='margin-top:10px;font-size:0.84rem;color:#475569;'>")
                                    .append("B\u1ea1n mu\u1ed1n mua g\u00f3i n\u00e0o? M\u00e3 gi\u1ea3m gi\u00e1 s\u1ebd \u0111\u01b0\u1ee3c \u00e1p d\u1ee5ng t\u1ef1 \u0111\u1ed9ng khi thanh to\u00e1n \u0111\u1ea5y!</div></div>");
                            out.print(bill.toString());
                            return;
                        } else {
                            String error = voucherService.getValidationError(code);
                            out.print(
                                    "<span style='color:#ef4444;'>\u274c "
                                            + (error != null ? error
                                                    : "M\u00e3 gi\u1ea3m gi\u00e1 kh\u00f4ng h\u1ee3p l\u1ec7.")
                                            + "</span>");
                            return;
                        }
                    }

                    // ── ACTION: confirm_payment ──────────────────────────────
                    if ("confirm_payment".equals(action)) {
                        out.print(handleConfirmPayment(chatUser, session));
                        return;
                    }

                    // ── ACTION: get_weather (Pro only) ──────────────────────
                    if ("get_weather".equals(action) && isPro(chatUser)) {
                        int sid = jsonAction.has("stationId") ? jsonAction.get("stationId").getAsInt() : 1;
                        out.print(weatherService.getWeatherCard(sid));
                        return;
                    }

                    // ── ACTION: draft_feedback (Pro only) ───────────────────
                    if ("draft_feedback".equals(action) && isPro(chatUser)) {
                        String cat = jsonAction.has("category") ? jsonAction.get("category").getAsString() : "General";
                        String subject = jsonAction.has("subject") ? jsonAction.get("subject").getAsString()
                                : "(không có tiêu đề)";
                        String content = jsonAction.has("content") ? jsonAction.get("content").getAsString() : "";
                        // Encode for safe embedding in JS onclick
                        String safeSubject = subject.replace("'", "\\'").replace("\"", "&quot;");
                        String safeContent = content.replace("'", "\\'").replace("\"", "&quot;");
                        String safecat = cat.replace("'", "\\'");
                        out.print(
                                "<div style='font-family:inherit;'>" +
                                        "  <div style='font-weight:700;font-size:0.95rem;margin-bottom:10px;color:#1e293b;'>"
                                        +
                                        "    📝 Phản hồi được soạn bởi AI" +
                                        "  </div>" +
                                        "  <div style='background:#f8fafc;border:1px solid #e2e8f0;border-radius:10px;padding:0.75rem 1rem;font-size:0.87rem;line-height:1.6;margin-bottom:10px;'>"
                                        +
                                        "    <div style='font-size:0.72rem;color:#94a3b8;font-weight:600;text-transform:uppercase;margin-bottom:4px;'>Loại: "
                                        + cat + "</div>" +
                                        "    <div style='font-weight:700;color:#0f172a;margin-bottom:4px;'>" + subject
                                        + "</div>" +
                                        "    <div style='color:#334155;'>" + content + "</div>" +
                                        "  </div>" +
                                        "  <div style='display:flex;gap:8px;'>" +
                                        "    <button onclick=\"sendChatbotMessage('xác nhận gửi feedback: " + safecat
                                        + " | " + safeSubject + " | " + safeContent + "')\" " +
                                        "            style='background:#059669;color:#fff;border:none;padding:7px 14px;border-radius:8px;font-size:0.83rem;font-weight:600;cursor:pointer;'>"
                                        +
                                        "      ✅ Xác nhận gửi" +
                                        "    </button>" +
                                        "    <span style='font-size:0.8rem;color:#64748b;align-self:center;'>Hoặc gõ lại để yêu cầu chỉnh sửa.</span>"
                                        +
                                        "  </div>" +
                                        "</div>");
                        return;
                    }

                    // ── ACTION: submit_feedback (Pro only) ──────────────────
                    if ("submit_feedback".equals(action) && isPro(chatUser)) {
                        String cat = jsonAction.has("category") ? jsonAction.get("category").getAsString() : "General";
                        String subject = jsonAction.has("subject") ? jsonAction.get("subject").getAsString()
                                : "(không có tiêu đề)";
                        String content = jsonAction.has("content") ? jsonAction.get("content").getAsString() : "";
                        UserFeedback fb = new UserFeedback();
                        fb.setUserID(chatUser.getUserID());
                        fb.setCategory(cat);
                        fb.setSubject(subject);
                        fb.setContent(content);
                        fb.setStatus("New");
                        boolean ok = new UserFeedbackDAO().save(fb);
                        if (ok) {
                            out.print(
                                    "<div style='background:#f0fdf4;border:1px solid #bbf7d0;border-radius:10px;padding:0.75rem 1rem;font-size:0.88rem;color:#166534;'>"
                                            +
                                            "  ✅ <b>Phản hồi đã được gửi tới admin!</b><br>" +
                                            "  Mình đã gửi phản hồi '<b>" + subject + "</b>' (Loại: " + cat
                                            + ") cho admin. Admin sẽ xem xét và phản hồi ssom nhất có thể. 👌" +
                                            "</div>");
                        } else {
                            out.print(
                                    "<span style='color:#ef4444;'>⚠️ Gửi phản hồi thất bại. Vui lòng thử lại!</span>");
                        }
                        return;
                    }

                    // ── ACTION: create_alert (Pro only) ─────────────────────
                    if ("create_alert".equals(action) && isPro(chatUser)) {
                        int sid = jsonAction.has("stationId") ? jsonAction.get("stationId").getAsInt() : 1;
                        double thresh = jsonAction.has("thresholdMM") ? jsonAction.get("thresholdMM").getAsDouble()
                                : 100.0;
                        String cond = jsonAction.has("condition") ? jsonAction.get("condition").getAsString() : ">";
                        String stName = sid == 1 ? "Hà Nội" : sid == 2 ? "Đà Nẵng" : "TP. Hồ Chí Minh";
                        AlertRule rule = new AlertRule();
                        rule.setUserID(chatUser.getUserID());
                        rule.setStationID(sid);
                        rule.setThresholdMM(thresh);
                        rule.setCondition(cond);
                        rule.setActive(true);
                        boolean ok = new AlertRuleDAO().save(rule);
                        if (ok) {
                            out.print(
                                    "<div style='background:#f0f9ff;border:1px solid #bae6fd;border-radius:10px;padding:0.75rem 1rem;font-size:0.88rem;color:#0c4a6e;'>"
                                            +
                                            "  🔔 <b>Cảnh báo đã được tạo!</b><br>" +
                                            "  Khi lượng mưa tại <b>" + stName + "</b> "
                                            + (">".equals(cond) ? "vượt quá" : "xuống dưới") +
                                            "  <b>" + String.format("%.0f mm", thresh)
                                            + "</b>, bạn sẽ nhận được cảnh báo ngay. " +
                                            "  Bạn có thể quản lý các cảnh báo tại <a href='alerts' style='color:#0284c7;'>Alert Rules</a>. 👍"
                                            +
                                            "</div>");
                        } else {
                            out.print(
                                    "<span style='color:#ef4444;'>⚠️ Tạo cảnh báo thất bại. Vui lòng thử lại!</span>");
                        }
                        return;
                    }

                    // ── ACTION: add_report_cart (Pro only) ──────────────────
                    if ("add_report_cart".equals(action) && isPro(chatUser)) {
                        int sid = jsonAction.has("stationId") ? jsonAction.get("stationId").getAsInt() : 1;
                        String fromDs = jsonAction.has("fromDate") ? jsonAction.get("fromDate").getAsString() : "";
                        String toDs = jsonAction.has("toDate") ? jsonAction.get("toDate").getAsString() : "";
                        String stName = sid == 1 ? "Hà Nội" : sid == 2 ? "Đà Nẵng" : "TP. Hồ Chí Minh";
                        try {
                            ReportCart cart = new ReportCart();
                            cart.setUserID(chatUser.getUserID());
                            cart.setStationID(sid);
                            cart.setFromDate(java.sql.Date.valueOf(fromDs));
                            cart.setToDate(java.sql.Date.valueOf(toDs));
                            new ReportCartDAO().add(cart);
                            out.print(
                                    "<div style='background:#faf5ff;border:1px solid #e9d5ff;border-radius:10px;padding:0.75rem 1rem;font-size:0.88rem;color:#5b21b6;'>"
                                            +
                                            "  🗂️ <b>Report Cart đã cập nhật!</b><br>" +
                                            "  Đã thêm báo cáo trạm <b>" + stName + "</b> tử <b>" + fromDs
                                            + "</b> đến <b>" + toDs + "</b> vào giỏ. " +
                                            "  Bạn có thể xuất báo cáo tại <a href='cart' style='color:#7c3aed;'>Report Cart</a>. 👌"
                                            +
                                            "</div>");
                        } catch (Exception ex) {
                            out.print(
                                    "<span style='color:#ef4444;'>⚠️ Ngày tháng không hợp lệ (cần format YYYY-MM-DD). Vui lòng thử lại!</span>");
                        }
                        return;
                    }

                } catch (JsonSyntaxException e) {
                    // Not a valid JSON – fall through to plain text reply
                }
            }

            // ── Normal conversational text reply ──────────────────────────────
            out.print(
                    "<div style='font-family:inherit; font-size: 0.95rem; line-height: 1.5; color: #1e293b; max-width: 100%; word-wrap: break-word;'>");
            out.print(aiResponse.replace("\n", "<br>"));
            out.print("</div>");

        } catch (Exception e) {
            e.printStackTrace();
            out.print("Hệ thống AI có vẻ đang quá tải đôi chút. Bạn vui lòng thử lại sau nhé! 😅");
        }
    }

    // ═════════════════════════════════════════════════════════════════════════
    // initiate_payment: tạo Pending order → render QR card vào chat
    // ═════════════════════════════════════════════════════════════════════════
    private String handleInitiatePayment(model.User chatUser, HttpSession session, int packageId) {
        // Đọc thông tin gói từ DB thay vì hardcode
        model.ServicePackage pkg = servicePackageDAO.getPackageById(packageId);
        if (pkg == null || pkg.getPrice() <= 0) {
            packageId = 2;
            pkg = servicePackageDAO.getPackageById(2);
        }
        double amount = pkg.getPrice();
        String packageName = pkg.getPackageName();

        String ref = "RA" + Calendar.getInstance().get(Calendar.YEAR)
                + java.util.UUID.randomUUID().toString().replace("-", "").substring(0, 8).toUpperCase();

        // ── Check session for voucher ────────────────────────────────
        String chatVoucher = (String) session.getAttribute("chatPendingVoucher");
        double originalAmount = amount;
        if (chatVoucher != null && !chatVoucher.isEmpty()) {
            model.Voucher v = new service.VoucherServiceImpl().validateVoucher(chatVoucher);
            if (v != null) {
                amount = new service.VoucherServiceImpl().applyDiscount(originalAmount, v.getDiscountPct());
            } else {
                chatVoucher = null;
            }
        }

        // Tạo Pending Order trong DB
        try {
            service.OrderService orderService = new service.OrderServiceImpl();
            if (chatVoucher != null) {
                orderService.createPendingOrder(chatUser.getUserID(), amount, packageId, ref, chatVoucher, originalAmount);
            } else {
                orderService.createPendingOrder(chatUser.getUserID(), amount, packageId, ref, null, originalAmount);
            }
        } catch (Exception e) {
            System.err.println("[ChatbotServlet] Error creating pending order: " + e.getMessage());
        }

        // Lưu ref vào session để dùng khi confirm
        session.setAttribute("chatPendingPaymentRef", ref);
        session.setAttribute("chatPendingPackageId", packageId);

        String amountFormatted = String.format("%,.0f", amount).replace(",", ".");

        // Render QR payment card HTML vào chat
        return "<div style='font-family:inherit;max-width:340px;'>" +
                "  <div style='background:linear-gradient(135deg,#0b6cb3,#1e90ff);color:#fff;border-radius:14px 14px 0 0;padding:1rem 1.25rem;'>"
                +
                "    <div style='font-size:0.75rem;opacity:0.85;margin-bottom:2px;'>🎯 Đơn hàng mới</div>" +
                "    <div style='font-weight:800;font-size:1.3rem;'>" + amountFormatted + "đ</div>" +
                "    <div style='font-size:0.82rem;opacity:0.9;margin-top:2px;'>📦 " + packageName + "</div>" +
                "  </div>" +
                "  <div style='background:#fff;border:1px solid #e2e8f0;border-top:none;border-radius:0 0 14px 14px;padding:1rem 1.25rem;'>"
                +
                "    <div style='text-align:center;margin-bottom:0.75rem;'>" +
                "      <img src='images/qr_vnpay.png' alt='QR Code' " +
                "           style='width:160px;height:160px;object-fit:contain;border:2px solid #e2e8f0;border-radius:10px;padding:4px;'"
                +
                "           onerror=\"this.src='https://api.qrserver.com/v1/create-qr-code/?size=160x160&data=" + ref
                + "'\"> " +
                "      <div style='font-size:0.72rem;color:#94a3b8;margin-top:4px;'>Quét QR bằng ứng dụng ngân hàng / MoMo</div>"
                +
                "    </div>" +
                "    <div style='background:#f8fafc;border:1px solid #e2e8f0;border-radius:8px;padding:0.6rem 0.8rem;margin-bottom:0.5rem;'>"
                +
                "      <div style='font-size:0.68rem;color:#94a3b8;font-weight:600;text-transform:uppercase;letter-spacing:0.05em;'>Nội dung chuyển khoản (bắt buộc)</div>"
                +
                "      <div style='font-family:monospace;font-weight:700;color:#7c3aed;font-size:0.9rem;word-break:break-all;margin-top:2px;'>"
                + ref + "</div>" +
                "    </div>" +
                "    <div style='font-size:0.8rem;color:#64748b;line-height:1.5;'>" +
                "      Sau khi chuyển khoản xong, nhắn với mình <b>\"đã chuyển tiền rồi\"</b> để mình xác nhận và nâng cấp tài khoản cho bạn nhé! 🎉"
                +
                "    </div>" +
                "  </div>" +
                "</div>";
    }

    // ═════════════════════════════════════════════════════════════════════════
    // confirm_payment: xác nhận đơn → nâng Pro → trả HTML thành công
    // ═════════════════════════════════════════════════════════════════════════
    private String handleConfirmPayment(model.User chatUser, HttpSession session) {
        String ref = (String) session.getAttribute("chatPendingPaymentRef");
        if (ref == null || ref.isEmpty()) {
            return "<span style='color:#ef4444;'>⚠️ Mình không tìm thấy đơn hàng nào đang chờ thanh toán. " +
                    "Bạn chọn gói muốn mua trước nhé!</span>";
        }

        try {
            service.OrderService orderService = new service.OrderServiceImpl();
            service.UserService userService = new service.UserServiceImpl();

            // 1. Xác nhận đơn trong DB
            orderService.confirmOrderByReference(ref);
            
            // Increment Voucher Usage if applicable
            String chatVoucher = (String) session.getAttribute("chatPendingVoucher");
            if (chatVoucher != null && !chatVoucher.isEmpty()) {
                new service.VoucherServiceImpl().incrementUsage(chatVoucher);
                session.removeAttribute("chatPendingVoucher");
            }

            // 2. Tính duration theo packageId (đọc từ DB)
            int packageId = session.getAttribute("chatPendingPackageId") != null
                    ? (int) session.getAttribute("chatPendingPackageId")
                    : 2;
            model.ServicePackage confirmPkg = servicePackageDAO.getPackageById(packageId);
            int durationMonths = (confirmPkg != null && confirmPkg.getDurationMonths() > 0)
                    ? confirmPkg.getDurationMonths() : 1;

            // 3. Nâng tier trong DB
            Calendar cal = Calendar.getInstance();
            if (chatUser.getExpiryDate() != null && chatUser.getExpiryDate().after(new java.util.Date())) {
                cal.setTime(chatUser.getExpiryDate());
            }
            cal.add(Calendar.MONTH, durationMonths);
            java.sql.Date newExpiry = new java.sql.Date(cal.getTimeInMillis());
            userService.updateUserTier(chatUser.getUserID(), "Pro", newExpiry);

            // 4. Cập nhật session
            chatUser.setTier("Pro");
            chatUser.setExpiryDate(newExpiry);
            session.setAttribute("user", chatUser);

            // 5. Xoá pending ref
            session.removeAttribute("chatPendingPaymentRef");
            session.removeAttribute("chatPendingPackageId");

            // 6. Gửi email biên lai (background)
            final String finalRef = ref;
            final java.sql.Date finalExpiry = newExpiry;
            final String uname = chatUser.getUsername();
            final String uemail = chatUser.getEmail();
            // Đọc tên gói từ DB
            final String emailPkgName = (confirmPkg != null) ? confirmPkg.getPackageName() : "Pro";
            final double emailFallbackAmt = (confirmPkg != null) ? confirmPkg.getPrice() : 50000;
            // Read actual amounts from confirmed order
            final model.Order confirmedOrder = orderService.getOrderByReference(ref);
            new Thread(() -> {
                try {
                    EmailService emailService = new EmailService();
                    double amt = confirmedOrder != null ? confirmedOrder.getAmount() : emailFallbackAmt;
                    Double origAmt = confirmedOrder != null ? confirmedOrder.getOriginalAmount() : null;
                    String vc = confirmedOrder != null ? confirmedOrder.getVoucherCode() : null;
                    emailService.sendPaymentReceipt(uemail, uname, emailPkgName, amt, finalRef, finalExpiry.toString(), origAmt, vc);
                } catch (Exception ex) {
                    System.err.println("[ChatbotServlet] Failed to send receipt email: " + ex.getMessage());
                }
            }).start();

            String pkgLabel = (confirmPkg != null)
                    ? confirmPkg.getPackageName() + " (" + confirmPkg.getDurationMonths() + " tháng)"
                    : "Pro (" + durationMonths + " tháng)";
            return "<div style='font-family:inherit;'>" +
                    "  <div style='display:flex;align-items:center;gap:0.6rem;margin-bottom:0.75rem;'>" +
                    "    <div style='width:40px;height:40px;background:linear-gradient(135deg,#d1fae5,#a7f3d0);border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:1.3rem;flex-shrink:0;'>✅</div>"
                    +
                    "    <div><div style='font-weight:800;font-size:1rem;color:#059669;'>Nâng cấp thành công! 🎉</div>"
                    +
                    "         <div style='font-size:0.8rem;color:#64748b;'>Tài khoản đã lên <b>Pro</b></div></div>" +
                    "  </div>" +
                    "  <div style='background:#f0fdf4;border:1px solid #bbf7d0;border-radius:10px;padding:0.75rem 1rem;font-size:0.85rem;color:#166534;line-height:1.6;'>"
                    +
                    "    🎊 Chúc mừng bạn đã nâng lên <b>" + pkgLabel + "</b>! " +
                    "Giờ mình sẵn sàng hỗ trợ bạn dự báo lượng mưa, phân tích rủi ro ngập hết công suất luôn nha! " +
                    "Reload lại trang để thấy đầy đủ tính năng Pro nhé 😊" +
                    "  </div>" +
                    "  <div style='margin-top:0.6rem;'>" +
                    "    <a href='DashboardServlet' style='display:inline-block;background:#059669;color:#fff;padding:0.45rem 1rem;border-radius:8px;font-size:0.82rem;font-weight:600;text-decoration:none;'>→ Vào Dashboard ngay</a>"
                    +
                    "  </div>" +
                    "</div>";

        } catch (Exception e) {
            System.err.println("[ChatbotServlet] Error in handleConfirmPayment: " + e.getMessage());
            e.printStackTrace();

            // Fallback: nâng cấp session dù lỗi DB
            Calendar cal = Calendar.getInstance();
            cal.add(Calendar.MONTH, 1);
            java.sql.Date newExpiry = new java.sql.Date(cal.getTimeInMillis());
            chatUser.setTier("Pro");
            chatUser.setExpiryDate(newExpiry);
            session.setAttribute("user", chatUser);
            session.removeAttribute("chatPendingPaymentRef");

            return "<div style='color:#059669;font-weight:600;'>✅ Xác nhận thành công! Tài khoản đã được nâng lên Pro. Reload trang để thấy tính năng mới nhé!</div>";
        }
    }

    // ═════════════════════════════════════════════════════════════════════════
    // generateForecast (unchanged)
    // ═════════════════════════════════════════════════════════════════════════
    private ForecastLog generateForecast(int stationId, String regionName, String targetMonth) {
        double predictedRainfall = 0.0;
        String riskLevel = "Bình thường";
        String nextMonth = targetMonth;
        String dataSource = "forecast";

        try {
            // Fetch historical data from DB (same as ForecastServlet)
            RainfallDataDAO rainfallDAO = new RainfallDataDAO();
            java.util.List<RainfallData> historicalData = rainfallDAO.getRainfallByStationId(stationId);

            JsonArray recordsArray = new JsonArray();
            for (RainfallData rd : historicalData) {
                com.google.gson.JsonObject record = new com.google.gson.JsonObject();
                record.addProperty("date", rd.getMeasureDate().toString());
                record.addProperty("rainfall_mm", rd.getRainfallMM());
                recordsArray.add(record);
            }

            // Call Flask ai_engine via HTTP (same as ForecastServlet)
            String jsonResponse = aiForecastService.generateForecast(
                    stationId, targetMonth, targetMonth, recordsArray);

            Gson gson = new Gson();
            com.google.gson.JsonObject responseObj = gson.fromJson(jsonResponse, com.google.gson.JsonObject.class);

            if ("success".equals(responseObj.get("status").getAsString())) {
                com.google.gson.JsonArray forecasts = responseObj.getAsJsonArray("forecasts");
                if (forecasts != null && forecasts.size() > 0) {
                    com.google.gson.JsonObject targetFc = forecasts.get(0).getAsJsonObject();
                    // Find matching month if specified
                    if (targetMonth != null && !targetMonth.isEmpty()) {
                        for (int i = 0; i < forecasts.size(); i++) {
                            com.google.gson.JsonObject fc = forecasts.get(i).getAsJsonObject();
                            if (targetMonth.equals(fc.get("month").getAsString())) {
                                targetFc = fc;
                                break;
                            }
                        }
                    }
                    nextMonth = targetFc.get("month").getAsString();
                    predictedRainfall = targetFc.get("predicted_rain_mm").getAsDouble();
                    riskLevel = targetFc.get("risk_level").getAsString();
                    if (responseObj.has("data_source")) {
                        dataSource = responseObj.get("data_source").getAsString();
                    }

                    ForecastLog log = new ForecastLog(
                            0, stationId, nextMonth, predictedRainfall, riskLevel,
                            new Timestamp(System.currentTimeMillis()), dataSource);
                    forecastService.saveForecast(stationId, nextMonth, predictedRainfall, riskLevel);
                    return log;
                }
            }

        } catch (Exception e) {
            System.err.println("[ChatbotServlet] generateForecast error: " + e.getMessage());
            e.printStackTrace();
        }

        // MOCK FALLBACK if Flask is down
        if (nextMonth == null || nextMonth.isEmpty()) {
            Calendar cal = Calendar.getInstance();
            cal.add(Calendar.MONTH, 1);
            nextMonth = new SimpleDateFormat("yyyy-MM").format(cal.getTime());
        }
        if (stationId == 1) {
            predictedRainfall = 80.5;
            riskLevel = "Bình thường";
        }
        if (stationId == 2) {
            predictedRainfall = 250.0;
            riskLevel = "Nguy cơ ngập";
        }
        if (stationId == 3) {
            predictedRainfall = 180.2;
            riskLevel = "Mưa lớn";
        }

        ForecastLog log = new ForecastLog(
                0, stationId, nextMonth, predictedRainfall, riskLevel, new Timestamp(System.currentTimeMillis()));
        forecastService.saveForecast(stationId, nextMonth, predictedRainfall, riskLevel);
        return log;
    }

    /** Returns true if user is Pro or Admin tier */
    private boolean isPro(model.User user) {
        if (user == null)
            return false;
        if ("Admin".equalsIgnoreCase(user.getRole()))
            return true;
        return "Pro".equalsIgnoreCase(user.getTier());
    }
}

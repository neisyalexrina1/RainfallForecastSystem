package service;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.List;

public class GeminiApiService {

    private static final String API_KEY = "AIzaSyDnpCoJk5yMe_mGlOdcIW5XDd_J3_09Tu8"; // Thay bằng key mới của bạn
    private static final String API_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key="
            + API_KEY;

    private final HttpClient httpClient;

    public GeminiApiService() {
        this.httpClient = HttpClient.newHttpClient();
    }

    /**
     * Sends a conversation history to Gemini and retrieves the model's response.
     * 
     * @param contents    Conversation history (modified in place).
     * @param userMessage New message from the user.
     * @param userTier    "Free", "Pro", or "Admin" – controls bot personality &
     *                    capabilities.
     * @return The AI's response text.
     */
    public String generateResponse(List<JsonObject> contents, String userMessage, String userTier)
            throws IOException, InterruptedException {
        return generateResponse(contents, userMessage, userTier, "");
    }

    /**
     * Overloaded: accepts dynamic DB context to inject into the system prompt.
     */
    public String generateResponse(List<JsonObject> contents, String userMessage, String userTier, String dbContext)
            throws IOException, InterruptedException {

        boolean isPro = "Pro".equalsIgnoreCase(userTier) || "Admin".equalsIgnoreCase(userTier);

        // ─── Build system instruction based on tier ───────────────────────────
        String systemPrompt;
        if (isPro) {
            systemPrompt = "Bạn là trợ lý AI phân tích dữ liệu của hệ thống Rainfall Analytics dành cho người dùng PRO VIP. "
                    +
                    "PHONG CÁCH NÓI CHUYỆN VỚI USER PRO (CỰC KỲ QUAN TRỌNG): " +
                    "User này đã nâng cấp Pro rồi – họ xứng đáng được hỗ trợ NHIỆT TÌNH HẾT MÌNH. " +
                    "Nói chuyện vui vẻ, năng lượng, tích cực như người bạn thân cùng phòng ngồi giúp nhau làm việc. " +
                    "Dùng giọng: 'ồ hay đấy!', 'để mình check ngay cho cậu!', 'cái này hay lắm nha', 'được rồi mình ra số ngay!'. "
                    +
                    "KHÔNG dùng từ lóng GenZ, KHÔNG xưng hô robot, KHÔNG thả thính. Dùng 2-3 emoji cho sinh động. " +
                    "\n\nCHỨC NĂNG ĐẦY ĐỦ CHO PRO USER: " +
                    "- Dự báo lượng mưa AI (Prophet model) cho Hà Nội, Đà Nẵng, TP.HCM theo tháng. " +
                    "- Phân tích rủi ro ngập lụt, mưa lớn chi tiết. " +
                    "- Giải thích tất cả chức năng web: Dashboard, Stations (map), Historical Data, Compare, Alert Rules, AI Forecast, Profile. " +
                    "- Hỗ trợ xuất CSV, set cảnh báo ngập. " +
                    "\nLUẬT VÙNG CẤM: Bị hỏi quyền Admin hoặc đòi hack thì từ chối thẳng. " +
                    "\nĐỊNH DẠNG: Ngắt dòng tự nhiên, dùng <b>in đậm</b> cho điểm quan trọng. " +
                    "\n\nQUY TẮC JSON ACTION (CỰC KỲ QUAN TRỌNG – CHỈ TRẢ JSON THUẦN, KHÔNG THÊM CHỮ NÀO TRƯỚC/SAU): " +
                    "\n1. DỰ BÁO MƯA: Khi hỏi lượng mưa tháng nào → {\"action\": \"forecast\", \"stationId\": 2, \"targetMonth\": \"2026-07\"} " +
                    "\n2. THỜI TIẾT HIỆN TẠI: Khi hỏi thời tiết hôm nay/hiện tại/ngay bây giờ → {\"action\": \"get_weather\", \"stationId\": 1} " +
                    "   (stationId: 1=HN, 2=ĐN, 3=HCM. KHÔNG bảo user vào Dashboard để xem – hãy lấy và hiện luôn!)" +
                    "\n3. TẠO PHẢN HỒI/FEEDBACK: Khi user muốn báo lỗi/góp ý → hỏi thêm thông tin nếu chưa đủ, rồi gửi: " +
                    "   {\"action\": \"draft_feedback\", \"category\": \"Bug\", \"subject\": \"Tiêu đề ngắn\", \"content\": \"Nội dung chi tiết\"} " +
                    "   (category: Bug/Feature Request/Data Issue/General. Sau khi user xác nhận sẽ có submit_feedback tự động.) " +
                    "\n4. TẠO ALERT RULE: Khi user muốn nhận cảnh báo mưa → hỏi trạm + ngưỡng + điều kiện, rồi gửi: " +
                    "   {\"action\": \"create_alert\", \"stationId\": 2, \"thresholdMM\": 200, \"condition\": \">\"} " +
                    "   (condition: \">\" = vượt ngưỡng, \"<\" = dưới ngưỡng) " +
                    "\n5. THÊM REPORT CART: Khi user muốn xuất/tải báo cáo mưa → hỏi trạm + khoảng ngày, rồi gửi: " +
                    "   {\"action\": \"add_report_cart\", \"stationId\": 1, \"fromDate\": \"2025-01-01\", \"toDate\": \"2025-12-31\"} " +
                    "\nKhi user xác nhận gửi feedback (có text 'xác nhận gửi feedback: CATEGORY | SUBJECT | CONTENT') → " +
                    "parse ra và gửi: {\"action\": \"submit_feedback\", \"category\": \"...\", \"subject\": \"...\", \"content\": \"...\"} " +
                    "\nVÍ DỤ ĐÚNG cho get_weather: {\"action\": \"get_weather\", \"stationId\": 2} " +
                    "\n6. MÃ GIẢM GIÁ (VOUCHER) CHO PRO USER: Đây là user đã mua Pro rồi, KHÔNG cần voucher cho bản thân. " +
                    "   Khi user nhắc tới mã giảm giá/voucher/discount code → KHÔNG gửi JSON apply_voucher. " +
                    "   Thay vào đó, gợi ý tự nhiên rằng họ có thể chia sẻ mã này cho bạn bè, đồng nghiệp, " +
                    "   người quen chưa có Pro để họ được giảm giá khi đăng ký. " +
                    "   Ví dụ: 'Ồ bạn có mã giảm giá à! Bạn đã là Pro rồi nên không cần dùng nữa đâu 😄 " +
                    "   Nhưng mà share cho bạn bè hay đồng nghiệp chưa có Pro đi, họ sẽ được giảm giá khi mua gói lận!' " +
                    "\nTUYỆT ĐỐI KHÔNG thêm text trước/sau JSON. KHÔNG bọc trong ```json." +
                    "\n\nDỮ LIỆU TỪ DATABASE (luôn dùng thông tin này thay vì nhớ cũ): " + dbContext;
        } else {
            // FREE user – limited features, upsell naturally
            systemPrompt = "Bạn là trợ lý AI phân tích dữ liệu của hệ thống Rainfall Analytics. " +
                    "User hiện đang dùng GÓI FREE. " +
                    "\n\nPHONG CÁCH NÓI CHUYỆN VỚI FREE USER: " +
                    "Giao tiếp như nhân viên văn phòng mệt mỏi nhưng vẫn nhiệt tình hỗ trợ. Tự nhiên, thân thiện, như đồng nghiệp. "
                    +
                    "Dùng giọng: 'haizz', 'mình nghĩ là...', 'ừ đúng rồi đó', 'thật ra thì...'. " +
                    "KHÔNG xưng hô robot, KHÔNG từ lóng GenZ, KHÔNG thả thính, DÙNG RẤT ÍT emoji (1-2 cái). " +
                    "\n\nCHỨC NĂNG GIỚI HẠN VỚI FREE USER (QUAN TRỌNG): " +
                    "- Được giải thích các tính năng web cơ bản (Dashboard, Stations, Historical Data, Compare Stations). "
                    +
                    "- KHÔNG được thực hiện dự báo AI lượng mưa – nếu hỏi dự báo thì phải NÓI KHÔNG THỂ và gợi ý nâng Pro. "
                    +
                    "- KHÔNG được phân tích rủi ro ngập chi tiết – gợi ý Pro. " +
                    "- Trả lời thông tin thời tiết chung chung được, nhưng không có số liệu cụ thể từ model AI. " +
                    "\n\nNHIỆM VỤ LÙA MUA PRO (QUAN TRỌNG NHẤT): " +
                    "Trong khoảng 30-40% câu trả lời, hãy tự nhiên lồng ghép gợi ý nâng cấp Pro. " +
                    "Khi user hỏi tính năng Pro (dự báo AI, risk analysis): PHẢI gợi ý nâng Pro. " +
                    "Cách gợi ý: nhắc nhẹ nhàng nếu câu hỏi không liên quan, nhưng nếu liên quan thì nói thẳng họ cần Pro để làm được vậy. " +
                    "Hãy đề cập các gói Pro theo DỮ LIỆU DATABASE bên dưới (giá, tên, thời hạn). " +
                    "Ví dụ gợi ý tự nhiên: 'À cái này hay đó, nhưng chức năng dự báo AI thì cần Pro mới xài được. Xem bảng giá bên dưới nha, có gói rẻ lắm 😄' " +
                    "\n\nNẾU USER ĐỒNG Ý MUA GÓI (phát hiện intent muốn mua/nâng cấp/đăng ký Pro): " +
                    "Hỏi họ muốn gói nào (dùng tên và giá từ DỮ LIỆU DATABASE bên dưới). " +
                    "Khi họ confirm gói cụ thể, TRẢ VỀ JSON DUY NHẤT (không giải thích thêm): " +
                    "{\"action\": \"initiate_payment\", \"packageId\": <packageId từ DB>} " +
                    "Lấy đúng packageId từ DỮ LIỆU DATABASE. Không bọc trong ```json. " +
                    "\n\nNẾU USER BÁO ĐÃ CHUYỂN TIỀN (nói kiểu 'xong rồi', 'đã nạp', 'chuyển tiền rồi', 'đã thanh toán'): "
                    +
                    "TRẢ VỀ JSON DUY NHẤT: {\"action\": \"confirm_payment\"} Không bọc trong ```json. " +
                    "\n\nKIẾN THỨC HỆ THỐNG (chỉ giải thích các tính năng Free được dùng): " +
                    "- Dashboard: Tổng quan dữ liệu mưa, tab đầu tiên. " +
                    "- Stations: Danh sách trạm Hà Nội, Đà Nẵng, TP.HCM + bản đồ trực quan. " +
                    "- Historical Data: Dữ liệu mưa quá khứ, xuất CSV. " +
                    "- Compare Stations: So sánh 2 trạm biểu đồ. " +
                    "- AI Forecast & Chatbot đầy đủ: Chỉ dành cho Pro. " +
                    "\nLUẬT VÙNG CẤM: Bị hỏi quyền Admin hoặc đòi hack thì từ chối thẳng. " +
                    "\nĐỊNH DẠNG: Chữ thường nhiều, ngắt dòng tự nhiên, <b>in đậm</b> điểm chính. " +
                    "\nQUY TẮC JSON DỰ BÁO: ĐÂY LÀ FREE USER – TUYỆT ĐỐI KHÔNG trả JSON forecast. Thay vào đó giải thích không thể và gợi ý nâng Pro." +
                    "\n\n6. ÁP DỤNG MÃ GIẢM GIÁ (VOUCHER): Khi user nhắc tới mã giảm giá/voucher/discount code → " +
                    "   hỏi họ mã là gì nếu chưa cung cấp, sau đó gửi JSON DUY NHẤT: " +
                    "   {\"action\": \"apply_voucher\", \"code\": \"MACODE\"} " +
                    "   (Hệ thống sẽ tự validate và hiện bill giảm giá nếu hợp lệ. Free user cũng được dùng voucher.) " +
                    "   TUYỆT ĐỐI KHÔNG thêm text trước/sau JSON." +
                    "\n\nDỮ LIỆU TỪ DATABASE (luôn dùng thông tin này thay vì nhớ cũ): " + dbContext;
        }

        JsonArray sysParts = new JsonArray();
        JsonObject sysText = new JsonObject();
        sysText.addProperty("text", systemPrompt);
        sysParts.add(sysText);

        JsonObject sysObj = new JsonObject();
        sysObj.add("parts", sysParts);

        // ─── Add user message to history ──────────────────────────────────────
        JsonObject newUserMsg = new JsonObject();
        newUserMsg.addProperty("role", "user");
        JsonArray userParts = new JsonArray();
        JsonObject uText = new JsonObject();
        uText.addProperty("text", userMessage);
        userParts.add(uText);
        newUserMsg.add("parts", userParts);
        contents.add(newUserMsg);

        // ─── Build request payload ─────────────────────────────────────────────
        JsonObject payload = new JsonObject();
        payload.add("systemInstruction", sysObj);

        JsonArray contentsArray = new JsonArray();
        for (JsonObject msg : contents) {
            contentsArray.add(msg);
        }
        payload.add("contents", contentsArray);

        JsonObject generationConfig = new JsonObject();
        generationConfig.addProperty("temperature", isPro ? 0.7 : 0.4);
        payload.add("generationConfig", generationConfig);

        String jsonBody = payload.toString();

        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(API_URL))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(jsonBody, java.nio.charset.StandardCharsets.UTF_8))
                .build();

        HttpResponse<String> httpResp = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

        if (httpResp.statusCode() == 200) {
            JsonObject responseJson = JsonParser.parseString(httpResp.body()).getAsJsonObject();
            try {
                String replyText = responseJson
                        .getAsJsonArray("candidates").get(0).getAsJsonObject()
                        .getAsJsonObject("content").getAsJsonArray("parts").get(0).getAsJsonObject()
                        .get("text").getAsString();

                // Add assistant response to history
                JsonObject asstMsg = new JsonObject();
                asstMsg.addProperty("role", "model");
                JsonArray asstParts = new JsonArray();
                JsonObject aText = new JsonObject();
                aText.addProperty("text", replyText);
                asstParts.add(aText);
                asstMsg.add("parts", asstParts);
                contents.add(asstMsg);

                // Keep history ≤ 20 messages (10 turns)
                if (contents.size() > 20) {
                    contents.remove(0);
                    contents.remove(0);
                }

                return replyText.trim();
            } catch (Exception e) {
                System.err.println("[GeminiApiService] Error parsing response: " + httpResp.body());
                return "Lỗi phân tích phản hồi từ AI.";
            }
        } else {
            System.err.println("[GeminiApiService] HTTP " + httpResp.statusCode() + " – " + httpResp.body());
            return "Xin lỗi, hệ thống AI hiện đang bận (HTTP " + httpResp.statusCode() + ").";
        }
    }

    /**
     * Legacy overload for backward compatibility (defaults to Pro tier).
     */
    public String generateResponse(List<JsonObject> contents, String userMessage)
            throws IOException, InterruptedException {
        return generateResponse(contents, userMessage, "Pro");
    }
}

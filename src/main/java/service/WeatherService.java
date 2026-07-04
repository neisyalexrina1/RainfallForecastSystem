package service;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;

/**
 * WeatherService — Gọi Open-Meteo API (keyless) để lấy thời tiết hiện tại
 * cho 3 thành phố: Hà Nội (1), Đà Nẵng (2), TP. Hồ Chí Minh (3).
 */
public class WeatherService {

    // stationId → tọa độ
    private static final double[][] COORDS = {
        {21.0285, 105.8542}, // 1 = Hà Nội
        {16.0471, 108.2062}, // 2 = Đà Nẵng
        {10.8231, 106.6297}  // 3 = TP.HCM
    };

    private static final String[] CITY_NAMES = {"Hà Nội", "Đà Nẵng", "TP. Hồ Chí Minh"};

    /**
     * Lấy thời tiết hiện tại cho stationId (1, 2, hoặc 3).
     * Trả về HTML card để render trong chatbot.
     */
    public String getWeatherCard(int stationId) {
        int idx = stationId - 1;
        if (idx < 0 || idx > 2) return "<span style='color:#ef4444;'>⚠️ Không tìm thấy trạm.</span>";

        double lat = COORDS[idx][0];
        double lon = COORDS[idx][1];
        String city = CITY_NAMES[idx];

        try {
            String urlStr = String.format(java.util.Locale.US,
                "https://api.open-meteo.com/v1/forecast?" +
                "latitude=%.4f&longitude=%.4f" +
                "&current=temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m,weather_code" +
                "&timezone=Asia%%2FBangkok",
                lat, lon);

            URL url = new URL(urlStr);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(8000);
            conn.setReadTimeout(8000);

            if (conn.getResponseCode() != 200) {
                return buildFallback(city, stationId);
            }

            BufferedReader reader = new BufferedReader(
                new InputStreamReader(conn.getInputStream(), "UTF-8"));
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) sb.append(line);
            reader.close();

            JsonObject json = JsonParser.parseString(sb.toString()).getAsJsonObject();
            JsonObject cur = json.getAsJsonObject("current");

            double temp     = cur.get("temperature_2m").getAsDouble();
            double humidity = cur.get("relative_humidity_2m").getAsDouble();
            double rain     = cur.get("precipitation").getAsDouble();
            double wind     = cur.get("wind_speed_10m").getAsDouble();
            int    code     = cur.get("weather_code").getAsInt();
            String desc     = mapWmoCode(code);
            String emoji    = mapWmoEmoji(code);
            String timeStr  = cur.has("time") ? cur.get("time").getAsString().replace("T", " ") : "N/A";

            // Risk hint
            String riskHint = "";
            String riskBg   = "rgba(16,185,129,0.08)";
            String riskColor= "#059669";
            if (rain > 50) {
                riskHint  = "⚠️ Mưa lớn – hạn chế di chuyển ra đường.";
                riskBg    = "rgba(239,68,68,0.10)";
                riskColor = "#dc2626";
            } else if (rain > 10) {
                riskHint  = "🌂 Mưa vừa – nên mang theo ô khi ra ngoài.";
                riskBg    = "rgba(245,158,11,0.10)";
                riskColor = "#b45309";
            } else if (rain > 0) {
                riskHint  = "🌦️ Có mưa nhẹ.";
                riskBg    = "rgba(14,165,233,0.10)";
                riskColor = "#0284c7";
            } else {
                riskHint  = "☀️ Trời khô, thuận lợi cho hoạt động ngoài trời.";
            }

            return "<div style='font-family:inherit;'>" +
                   "  <div style='font-weight:700;font-size:1rem;margin-bottom:10px;color:#1e293b;'>" +
                   "    " + emoji + " Thời tiết hiện tại – " + city +
                   "  </div>" +
                   "  <table style='width:100%;border-collapse:collapse;font-size:0.87rem;'>" +
                   "    <tr><td style='padding:5px 8px;color:#64748b;width:44%;'>🌡️ Nhiệt độ</td>" +
                   "        <td style='padding:5px 8px;font-weight:700;color:#0f172a;'>" + String.format("%.1f°C", temp) + "</td></tr>" +
                   "    <tr style='background:rgba(0,0,0,0.02);'>" +
                   "        <td style='padding:5px 8px;color:#64748b;'>💧 Lượng mưa hiện tại</td>" +
                   "        <td style='padding:5px 8px;font-weight:600;color:#0284c7;'>" + String.format("%.1f mm", rain) + "</td></tr>" +
                   "    <tr><td style='padding:5px 8px;color:#64748b;'>💦 Độ ẩm</td>" +
                   "        <td style='padding:5px 8px;'>" + String.format("%.0f%%", humidity) + "</td></tr>" +
                   "    <tr style='background:rgba(0,0,0,0.02);'>" +
                   "        <td style='padding:5px 8px;color:#64748b;'>💨 Gió</td>" +
                   "        <td style='padding:5px 8px;'>" + String.format("%.1f km/h", wind) + "</td></tr>" +
                   "    <tr><td style='padding:5px 8px;color:#64748b;'>🌤️ Tình trạng</td>" +
                   "        <td style='padding:5px 8px;font-weight:600;'>" + desc + "</td></tr>" +
                   "    <tr style='background:rgba(0,0,0,0.02);'>" +
                   "        <td style='padding:5px 8px;color:#64748b;'>🕐 Cập nhật</td>" +
                   "        <td style='padding:5px 8px;font-size:0.8rem;color:#64748b;'>" + timeStr + "</td></tr>" +
                   "  </table>" +
                   "  <div style='margin-top:10px;padding:9px 12px;background:" + riskBg + ";border-radius:8px;" +
                   "       font-size:0.87rem;color:" + riskColor + ";'>" + riskHint + "</div>" +
                   "</div>";

        } catch (Exception e) {
            System.err.println("[WeatherService] Error: " + e.getMessage());
            return buildFallback(city, stationId);
        }
    }

    private String buildFallback(String city, int stationId) {
        String[][] fallback = {
            {"22.5°C", "Vài cơn mây", "0 mm", "70%", "10 km/h", "☁️"},
            {"28.0°C", "Có mưa dông", "15 mm", "82%", "20 km/h", "⛈️"},
            {"32.5°C", "Nắng nóng", "0 mm", "65%", "8 km/h", "☀️"}
        };
        int i = stationId - 1;
        String[] f = fallback[i];
        return "<div style='font-family:inherit;'>" +
               "  <div style='font-weight:700;font-size:1rem;margin-bottom:8px;color:#1e293b;'>" +
               "    " + f[5] + " Thời tiết – " + city + " <span style='font-size:0.75rem;color:#94a3b8;'>(dữ liệu ước tính)</span>" +
               "  </div>" +
               "  <table style='width:100%;border-collapse:collapse;font-size:0.87rem;'>" +
               "    <tr><td style='padding:5px 8px;color:#64748b;width:44%;'>🌡️ Nhiệt độ</td><td style='padding:5px 8px;font-weight:700;'>" + f[0] + "</td></tr>" +
               "    <tr style='background:rgba(0,0,0,0.02);'><td style='padding:5px 8px;color:#64748b;'>💧 Lượng mưa</td><td style='padding:5px 8px;color:#0284c7;font-weight:600;'>" + f[2] + "</td></tr>" +
               "    <tr><td style='padding:5px 8px;color:#64748b;'>💦 Độ ẩm</td><td style='padding:5px 8px;'>" + f[3] + "</td></tr>" +
               "    <tr style='background:rgba(0,0,0,0.02);'><td style='padding:5px 8px;color:#64748b;'>🌤️ Tình trạng</td><td style='padding:5px 8px;font-weight:600;'>" + f[1] + "</td></tr>" +
               "  </table>" +
               "  <div style='margin-top:8px;font-size:0.78rem;color:#94a3b8;'>⚠️ Không thể kết nối Open-Meteo, hiển thị dữ liệu ước tính.</div>" +
               "</div>";
    }

    private String mapWmoCode(int code) {
        if (code == 0)                         return "Trời quang";
        if (code <= 3)                         return "Mây rải rác";
        if (code == 45 || code == 48)          return "Có sương mù";
        if (code >= 51 && code <= 55)          return "Mưa phùn nhẹ";
        if (code >= 61 && code <= 65)          return "Có mưa";
        if (code >= 71 && code <= 75)          return "Có tuyết rơi";
        if (code >= 80 && code <= 82)          return "Mưa rào";
        if (code == 95 || code >= 96)          return "Có dông mạnh";
        return "Thời tiết ổn định";
    }

    private String mapWmoEmoji(int code) {
        if (code == 0)                         return "☀️";
        if (code <= 3)                         return "⛅";
        if (code == 45 || code == 48)          return "🌫️";
        if (code >= 51 && code <= 65)          return "🌧️";
        if (code >= 71 && code <= 75)          return "❄️";
        if (code >= 80 && code <= 82)          return "🌦️";
        if (code == 95 || code >= 96)          return "⛈️";
        return "🌤️";
    }
}

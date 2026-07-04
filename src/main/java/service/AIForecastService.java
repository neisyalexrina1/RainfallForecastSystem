package service;

import dao.StationDAO;
import model.Station;

import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;

import com.google.gson.JsonArray;

/**
 * AIForecastService — calls the Flask ai_engine on localhost:5001.
 * Falls back to the CLI Python script if Flask is not running.
 */
public class AIForecastService {

    private static final String FLASK_BASE_URL = "http://localhost:5001";

    public String generateForecast(int stationID, String targetStartMonth, String targetEndMonth, JsonArray records)
            throws Exception {
        StationDAO sd = new StationDAO();
        Station s = sd.getStationById(stationID);
        if (s == null)
            throw new Exception("Station not found: " + stationID);

        // Build JSON body
        StringBuilder bodyBuilder = new StringBuilder();
        bodyBuilder.append(String.format(
                "{\"station_id\":%d,\"station_name\":\"%s\"",
                stationID, s.getStationName()));
        if (targetStartMonth != null && !targetStartMonth.isEmpty()) {
            bodyBuilder.append(String.format(",\"target_start_month\":\"%s\"", targetStartMonth));
        }
        if (targetEndMonth != null && !targetEndMonth.isEmpty()) {
            bodyBuilder.append(String.format(",\"target_end_month\":\"%s\"", targetEndMonth));
        }
        if (records != null && records.size() > 0) {
            bodyBuilder.append(String.format(",\"records\":%s", records.toString()));
        }
        bodyBuilder.append("}");

        String body = bodyBuilder.toString();

        return postJson(FLASK_BASE_URL + "/forecast", body);
    }

    /** Simple HTTP POST helper */
    private String postJson(String endpoint, String body) throws Exception {
        URL url = new URL(endpoint);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setDoOutput(true);
        conn.setConnectTimeout(10000);
        conn.setReadTimeout(60000);

        try (OutputStream os = conn.getOutputStream()) {
            os.write(body.getBytes(StandardCharsets.UTF_8));
        }

        int code = conn.getResponseCode();
        InputStream is = (code < 400) ? conn.getInputStream() : conn.getErrorStream();
        StringBuilder sb = new StringBuilder();
        try (BufferedReader br = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8))) {
            String line;
            while ((line = br.readLine()) != null)
                sb.append(line);
        }
        return sb.toString();
    }

    /** Calls /model-info endpoint */
    public String getModelInfo(int stationID) throws Exception {
        return postJson(FLASK_BASE_URL + "/model-info",
                String.format("{\"station_id\":%d}", stationID));
    }

    /** Calls /anomaly-detect endpoint */
    public String detectAnomalies(int stationID) throws Exception {
        return postJson(FLASK_BASE_URL + "/anomaly-detect",
                String.format("{\"station_id\":%d}", stationID));
    }
}

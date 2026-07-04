package controller;

import dao.RainfallDataDAO;
import dao.StationDAO;
import model.Station;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDate;
import java.util.*;

/**
 * ChartDataServlet — API endpoint for dynamic multi-station comparison.
 *
 * GET /api/chart-data
 *   Params:
 *     stationIds  — comma-separated list, e.g. "1,2,3"  (required)
 *     year        — 4-digit year for monthly view (optional, default = latest year with data)
 *     type        — "monthly" (default) or "yearly"
 *
 * Returns JSON suitable for Chart.js:
 *   {
 *     labels: ["Jan","Feb",...],
 *     datasets: [
 *       { stationId: 1, stationName: "Hà Nội", data: [12.3,...] },
 *       ...
 *     ],
 *     stats: [
 *       { stationId: 1, total: 1230.5, avg: 102.5, max: 215.3, min: 0.0 },
 *       ...
 *     ]
 *   }
 */
@WebServlet("/api/chart-data")
public class ChartDataServlet extends HttpServlet {

    private final RainfallDataDAO rainfallDAO = new RainfallDataDAO();
    private final StationDAO      stationDAO  = new StationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json; charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache");
        PrintWriter out = response.getWriter();

        try {
            // ── Parse stationIds ─────────────────────────────────────────────
            String idsParam = request.getParameter("stationIds");
            if (idsParam == null || idsParam.isBlank()) {
                out.print("{\"error\":\"stationIds parameter is required\"}");
                return;
            }
            List<Integer> stationIds = new ArrayList<>();
            for (String s : idsParam.split(",")) {
                try { stationIds.add(Integer.parseInt(s.trim())); } catch (NumberFormatException ignored) {}
            }
            if (stationIds.isEmpty()) {
                out.print("{\"error\":\"No valid stationIds\"}");
                return;
            }

            // ── Parse type & year ────────────────────────────────────────────
            String type    = request.getParameter("type");
            boolean yearly = "yearly".equals(type);

            String yearParam = request.getParameter("year");
            int year;
            if (yearParam != null && !yearParam.isBlank()) {
                year = Integer.parseInt(yearParam);
            } else {
                Integer latestYear = rainfallDAO.getLatestYearWithData();
                year = (latestYear != null) ? latestYear : LocalDate.now().getYear();
            }

            // ── Station name map ─────────────────────────────────────────────
            List<Station> allStations = stationDAO.getAllStations();
            Map<Integer, String> nameMap = new LinkedHashMap<>();
            for (Station s : allStations) nameMap.put(s.getStationID(), s.getStationName());

            // ── Fetch and bucket data ────────────────────────────────────────
            int buckets = yearly ? 5 : 12;
            int startYear = LocalDate.now().getYear() - 4;

            // stationId -> array of buckets (months 1-12 or years 0-4)
            Map<Integer, double[]> dataMap = new LinkedHashMap<>();
            for (int sid : stationIds) dataMap.put(sid, new double[buckets]);

            if (yearly) {
                List<Object[]> rows = rainfallDAO.getYearlyAggregates(5);
                for (Object[] row : rows) {
                    int yr  = ((Number) row[0]).intValue();
                    int sid = ((Number) row[1]).intValue();
                    double v = ((Number) row[2]).doubleValue();
                    int idx = yr - startYear;
                    if (idx >= 0 && idx < 5 && dataMap.containsKey(sid)) {
                        dataMap.get(sid)[idx] = v;
                    }
                }
            } else {
                List<Object[]> rows = rainfallDAO.getMonthlyAggregates(year);
                for (Object[] row : rows) {
                    int mo  = ((Number) row[0]).intValue() - 1; // 0-based
                    int sid = ((Number) row[1]).intValue();
                    double v = ((Number) row[2]).doubleValue();
                    if (mo >= 0 && mo < 12 && dataMap.containsKey(sid)) {
                        dataMap.get(sid)[mo] = v;
                    }
                }
            }

            // ── Build JSON ───────────────────────────────────────────────────
            StringBuilder json = new StringBuilder("{");

            // Labels
            json.append("\"labels\":[");
            if (yearly) {
                for (int i = 0; i < 5; i++) {
                    if (i > 0) json.append(",");
                    json.append("\"").append(startYear + i).append("\"");
                }
            } else {
                String[] months = {"Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"};
                for (int i = 0; i < 12; i++) {
                    if (i > 0) json.append(",");
                    json.append("\"").append(months[i]).append("\"");
                }
            }
            json.append("],");

            // Datasets
            json.append("\"datasets\":[");
            boolean firstDs = true;
            for (int sid : stationIds) {
                if (!firstDs) json.append(",");
                firstDs = false;
                double[] vals = dataMap.getOrDefault(sid, new double[buckets]);
                json.append("{\"stationId\":").append(sid)
                    .append(",\"stationName\":\"").append(nameMap.getOrDefault(sid, "Station " + sid)).append("\"")
                    .append(",\"data\":[");
                for (int i = 0; i < vals.length; i++) {
                    if (i > 0) json.append(",");
                    json.append(String.format(Locale.US, "%.2f", vals[i]));
                }
                json.append("]}");
            }
            json.append("],");

            // Stats: total, avg, max, min per station
            json.append("\"stats\":[");
            boolean firstSt = true;
            for (int sid : stationIds) {
                if (!firstSt) json.append(",");
                firstSt = false;
                double[] vals = dataMap.getOrDefault(sid, new double[buckets]);
                double total = 0, maxV = Double.MIN_VALUE, minV = Double.MAX_VALUE;
                int nonZero = 0;
                for (double v : vals) { total += v; if (v > maxV) maxV = v; if (v < minV) minV = v; if (v > 0) nonZero++; }
                double avg = nonZero > 0 ? total / nonZero : 0;
                json.append(String.format(Locale.US,
                        "{\"stationId\":%d,\"stationName\":\"%s\",\"total\":%.2f,\"avg\":%.2f,\"max\":%.2f,\"min\":%.2f}",
                        sid, nameMap.getOrDefault(sid, "Station " + sid),
                        total, avg, maxV == Double.MIN_VALUE ? 0 : maxV, minV == Double.MAX_VALUE ? 0 : minV));
            }
            json.append("],");

            // Year used (for monthly view)
            json.append("\"year\":").append(year).append("}");

            out.print(json.toString());

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"error\":\"" + e.getMessage().replace("\"", "'") + "\"}");
        }
    }
}

package controller;

import dao.RainfallDataDAO;
import dao.StationDAO;
import model.RainfallData;
import model.Station;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Date;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * ExportServlet — Streams rainfall historical data as a downloadable CSV.
 *
 * GET /export
 *   Params:
 *     stationId  (optional) — filter by station; if omitted, exports ALL stations
 *     startDate  (optional) — yyyy-MM-dd; defaults to 5 years ago
 *     endDate    (optional) — yyyy-MM-dd; defaults to today
 *
 * AuthFilter already guards this URL — servlet only sees authenticated users.
 */
@WebServlet("/export")
public class ExportServlet extends HttpServlet {

    private final RainfallDataDAO rainfallDAO = new RainfallDataDAO();
    private final StationDAO      stationDAO  = new StationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ── Parse params ──────────────────────────────────────────────────────
        String stationIdStr = request.getParameter("stationId");
        String startStr     = request.getParameter("startDate");
        String endStr       = request.getParameter("endDate");

        Integer stationId = (stationIdStr != null && !stationIdStr.isBlank())
                ? Integer.parseInt(stationIdStr) : null;

        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd");
        LocalDate today = LocalDate.now();

        Date startDate = Date.valueOf(
                (startStr != null && !startStr.isBlank()) ? startStr
                        : today.minusYears(5).format(fmt));
        Date endDate = Date.valueOf(
                (endStr != null && !endStr.isBlank()) ? endStr : today.format(fmt));

        // ── Build station name lookup ─────────────────────────────────────────
        List<Station> stations = stationDAO.getAllStations();
        Map<Integer, String> nameMap = new HashMap<>();
        for (Station s : stations) {
            nameMap.put(s.getStationID(), s.getStationName());
        }

        // ── Query data ───────────────────────────────────────────────────────
        List<RainfallData> data = rainfallDAO.getFilteredRainfallData(stationId, startDate, endDate);

        // ── Build filename ───────────────────────────────────────────────────
        String stationLabel = (stationId != null)
                ? nameMap.getOrDefault(stationId, "station" + stationId).replace(" ", "_")
                : "all_stations";
        String filename = String.format("rainfall_%s_%s_to_%s.csv",
                stationLabel, startStr != null ? startStr : startDate,
                endStr != null ? endStr : endDate);

        // ── Set HTTP headers for download ────────────────────────────────────
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\"");
        response.setCharacterEncoding("UTF-8");

        // ── Write CSV ────────────────────────────────────────────────────────
        PrintWriter out = response.getWriter();

        // BOM for Excel UTF-8 compatibility
        out.print('\uFEFF');

        // Header row
        out.println("Date,StationID,StationName,RainfallMM");

        for (RainfallData row : data) {
            String stName = nameMap.getOrDefault(row.getStationID(), "Unknown");
            out.printf("%s,%d,\"%s\",%.2f%n",
                    row.getMeasureDate(),
                    row.getStationID(),
                    stName,
                    row.getRainfallMM());
        }

        out.flush();
    }
}

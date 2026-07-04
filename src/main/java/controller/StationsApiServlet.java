package controller;

import dao.StationDAO;
import model.Station;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

/**
 * StationsApiServlet — Returns all stations as JSON.
 * Used by compare.jsp to populate the station picker dynamically.
 *
 * GET /api/stations
 * Response: [{"stationID": 1, "stationName": "Hà Nội", "region": "North"}, ...]
 */
@WebServlet("/api/stations")
public class StationsApiServlet extends HttpServlet {

    private final StationDAO stationDAO = new StationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json; charset=UTF-8");
        response.setHeader("Cache-Control", "max-age=300"); // cache 5 min — stations don't change often

        List<Station> stations = stationDAO.getAllStations();
        PrintWriter out = response.getWriter();

        // Build JSON manually (no Gson dep needed)
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < stations.size(); i++) {
            Station s = stations.get(i);
            if (i > 0) json.append(",");
            json.append("{\"stationID\":").append(s.getStationID())
                .append(",\"stationName\":\"").append(s.getStationName().replace("\"", "'")).append("\"")
                .append(",\"region\":\"").append(s.getRegion() != null ? s.getRegion().replace("\"", "'") : "").append("\"")
                .append("}");
        }
        json.append("]");
        out.print(json.toString());
    }
}

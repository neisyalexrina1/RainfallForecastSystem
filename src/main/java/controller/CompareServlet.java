package controller;

import dao.StationDAO;
import model.Station;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

/**
 * CompareServlet — Serves the multi-station comparison page.
 *
 * GET /compare → loads all stations into request scope, forwards to compare.jsp
 *
 * compare.jsp then uses /api/stations and /api/chart-data for AJAX data.
 */
@WebServlet("/compare")
public class CompareServlet extends HttpServlet {

    private final StationDAO stationDAO = new StationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Put station list in scope for the initial page render
        // (compare.jsp also loads them via AJAX, this is a fallback)
        List<Station> stations = stationDAO.getAllStations();
        request.setAttribute("stationList", stations);
        request.getRequestDispatcher("compare.jsp").forward(request, response);
    }
}

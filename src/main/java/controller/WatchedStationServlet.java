package controller;

import dao.WatchedStationDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/WatchedStationServlet")
public class WatchedStationServlet extends HttpServlet {

    private final WatchedStationDAO watchedDAO = new WatchedStationDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(401);
            response.getWriter().write("{\"success\":false, \"message\":\"Unauthorized\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        String action = request.getParameter("action");

        if ("toggle".equals(action)) {
            try {
                int stationId = Integer.parseInt(request.getParameter("stationId"));
                boolean isNowWatched = watchedDAO.toggleWatch(user.getUserID(), stationId);
                
                response.getWriter().write("{\"success\":true, \"isWatched\":" + isNowWatched + "}");
            } catch (Exception e) {
                response.setStatus(500);
                response.getWriter().write("{\"success\":false, \"message\":\"" + e.getMessage() + "\"}");
            }
        } else {
            response.setStatus(400);
            response.getWriter().write("{\"success\":false, \"message\":\"Invalid action\"}");
        }
    }
}

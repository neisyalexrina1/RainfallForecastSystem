package controller;

import dao.AlertRuleDAO;
import dao.StationDAO;
import model.AlertRule;
import model.Station;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

/**
 * AlertServlet — CRUD management for user rainfall alert rules.
 *
 * GET  /alerts            → show alert_rules.jsp with user's rules
 * POST /alerts?action=create  → create new rule
 * POST /alerts?action=delete  → delete a rule
 * POST /alerts?action=toggle  → toggle active/inactive
 */
@WebServlet("/alerts")
public class AlertServlet extends HttpServlet {

    private final AlertRuleDAO alertDAO  = new AlertRuleDAO();
    private final StationDAO   stationDAO = new StationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        List<AlertRule> rules    = alertDAO.getByUser(user.getUserID());
        List<Station>   stations = stationDAO.getAllStations();

        request.setAttribute("alertRules", rules);
        request.setAttribute("stationList", stations);
        request.getRequestDispatcher("alert_rules.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("create".equals(action)) {
            handleCreate(request, user);
        } else if ("delete".equals(action)) {
            handleDelete(request);
        } else if ("toggle".equals(action)) {
            handleToggle(request);
        }

        response.sendRedirect("alerts");
    }

    private void handleCreate(HttpServletRequest request, User user) {
        try {
            int    stationId   = Integer.parseInt(request.getParameter("stationId"));
            double threshold   = Double.parseDouble(request.getParameter("thresholdMM"));
            String condition   = request.getParameter("condition"); // ">" or "<"

            if (!">".equals(condition) && !"<".equals(condition)) return;

            AlertRule rule = new AlertRule();
            rule.setUserID(user.getUserID());
            rule.setStationID(stationId);
            rule.setThresholdMM(threshold);
            rule.setCondition(condition);
            rule.setActive(true);
            alertDAO.save(rule);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void handleDelete(HttpServletRequest request) {
        try {
            int alertId = Integer.parseInt(request.getParameter("alertId"));
            alertDAO.delete(alertId);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void handleToggle(HttpServletRequest request) {
        try {
            int alertId = Integer.parseInt(request.getParameter("alertId"));
            alertDAO.toggleActive(alertId);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}

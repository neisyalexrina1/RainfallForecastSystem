package controller;

import dao.ForecastRequestDAO;
import dao.ReportCartDAO;
import dao.StationDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.ForecastRequest;
import model.ReportCart;
import model.Station;
import model.User;

import java.io.IOException;
import java.sql.Date;
import java.util.List;

/**
 * ReportCartServlet — Module 6 (Cart equivalent for rainfall reports).
 * GET /cart → show cart page
 * POST /cart?action=add → add report item
 * POST /cart?action=remove → remove item
 * POST /cart?action=checkout → convert cart to ForecastRequest(s)
 */
@WebServlet("/cart")
public class ReportCartServlet extends HttpServlet {

    private final ReportCartDAO cartDAO = new ReportCartDAO();
    private final ForecastRequestDAO reqDAO = new ForecastRequestDAO();
    private final StationDAO stationDAO = new StationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        List<ReportCart> items = cartDAO.getActiveByUser(user.getUserID());
        List<Station> stations = stationDAO.getAllStations();

        req.setAttribute("cartItems", items);
        req.setAttribute("stations", stations);
        req.setAttribute("cartCount", items.size());
        req.getRequestDispatcher("/report_cart.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        String action = req.getParameter("action");

        if ("add".equals(action)) {
            addItem(req, resp, user);
        } else if ("remove".equals(action)) {
            removeItem(req, resp);
        } else if ("checkout".equals(action)) {
            checkout(req, resp, user);
        } else {
            resp.sendRedirect(req.getContextPath() + "/cart");
        }
    }

    private void addItem(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {
        try {
            int stationID = Integer.parseInt(req.getParameter("stationID"));
            String fromStr = req.getParameter("fromDate");
            String toStr = req.getParameter("toDate");

            ReportCart cart = new ReportCart();
            cart.setUserID(user.getUserID());
            cart.setStationID(stationID);
            cart.setFromDate(Date.valueOf(fromStr));
            cart.setToDate(Date.valueOf(toStr));
            cartDAO.add(cart);

            req.getSession().setAttribute("cartSuccess", "Đã thêm báo cáo vào giỏ!");
        } catch (Exception e) {
            req.getSession().setAttribute("cartError", "Lỗi khi thêm: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/cart");
    }

    private void removeItem(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        try {
            int cartID = Integer.parseInt(req.getParameter("cartID"));
            cartDAO.remove(cartID);
        } catch (Exception ignored) {
        }
        resp.sendRedirect(req.getContextPath() + "/cart");
    }

    private void checkout(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {
        // Free users can only check out monthly reports
        List<ReportCart> items = cartDAO.getActiveByUser(user.getUserID());
        if (items.isEmpty()) {
            req.getSession().setAttribute("cartError", "Giỏ báo cáo trống.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        // Convert each cart item to a ForecastRequest
        for (ReportCart item : items) {
            ForecastRequest fr = new ForecastRequest();
            fr.setUserID(item.getUserID());
            fr.setStationID(item.getStationID());
            fr.setFromDate(item.getFromDate());
            fr.setToDate(item.getToDate());
            fr.setStatus("PENDING");
            reqDAO.create(fr);
        }

        // Clear the cart
        cartDAO.clearByUser(user.getUserID());
        req.getSession().setAttribute("cartSuccess",
                "Đã gửi " + items.size() + " yêu cầu dự báo! Admin sẽ xử lý trong thời gian sớm nhất.");
        resp.sendRedirect(req.getContextPath() + "/requests");
    }
}

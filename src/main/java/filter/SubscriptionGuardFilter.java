package filter;

import dao.UserDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import model.User;

import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;

/**
 * SubscriptionGuardFilter — Protects Pro-only features (forecast/chatbot).
 * If a Pro user's subscription has expired, automatically downgrades them to
 * Free
 * and sets a session flag so the JSP can show an upgrade popup.
 */
@WebFilter(urlPatterns = { "/forecast", "/chatbot" })
public class SubscriptionGuardFilter implements Filter {

    private final UserDAO userDAO = new UserDAO();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            chain.doFilter(request, response);
            return;
        }

        // Check subscription expiry
        if ("Pro".equals(user.getTier())) {
            Date expiry = user.getExpiryDate();
            if (expiry != null && expiry.toLocalDate().isBefore(LocalDate.now())) {
                // Downgrade in DB
                user.setTier("Free");
                user.setExpiryDate(null);
                userDAO.update(user);
                // Update session
                session.setAttribute("user", user);
                session.setAttribute("subscriptionExpired", true);
            } else {
                session.removeAttribute("subscriptionExpired");
            }
        }

        // Free user trying to access forecast/chatbot — set flag for popup, but still
        // allow page load
        // (The JSP will show a locked state / upgrade popup)
        if ("Free".equals(user.getTier())) {
            session.setAttribute("showUpgradePopup", true);
        } else {
            session.removeAttribute("showUpgradePopup");
        }

        chain.doFilter(request, response);
    }
}

package listener;

import dao.ReportCartDAO;
import dao.UserDAO;
import jakarta.servlet.annotation.WebListener;
import jakarta.servlet.http.*;
import model.User;

import java.sql.Timestamp;
import java.util.logging.Logger;

/**
 * SessionActivityListener — HttpSessionListener + HttpSessionAttributeListener.
 *
 * Features:
 * 1. sessionDestroyed: marks any active ReportCart items as abandoned (for
 * analytics)
 * 2. attributeAdded("user"): updates LastLoginAt and increments LoginCount on
 * login
 * 3. sessionCreated: logs active session count (visible in admin dashboard)
 */
@WebListener
public class SessionActivityListener implements HttpSessionListener, HttpSessionAttributeListener {

    private static final Logger log = Logger.getLogger(SessionActivityListener.class.getName());
    private static volatile int activeSessions = 0;

    private final ReportCartDAO cartDAO = new ReportCartDAO();
    private final UserDAO userDAO = new UserDAO();

    // ── SessionListener ──────────────────────────────────────────────────────

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        activeSessions++;
        log.fine("[SessionListener] Session created. Active sessions: " + activeSessions);
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        activeSessions = Math.max(0, activeSessions - 1);
        HttpSession session = se.getSession();
        try {
            User user = (User) session.getAttribute("user");
            if (user != null) {
                // Mark any unredeemed cart items as abandoned
                long cartCount = cartDAO.countByUser(user.getUserID());
                if (cartCount > 0) {
                    cartDAO.markAbandoned(user.getUserID());
                    log.info("[SessionListener] Marked " + cartCount + " cart items as abandoned for user: "
                            + user.getUsername());
                }
            }
        } catch (Exception ex) {
            log.warning("[SessionListener] Error on session destroy: " + ex.getMessage());
        }
    }

    // ── SessionAttributeListener ─────────────────────────────────────────────

    @Override
    public void attributeAdded(HttpSessionBindingEvent event) {
        if ("user".equals(event.getName())) {
            User user = (User) event.getValue();
            if (user != null) {
                try {
                    // Update LastLoginAt and LoginCount
                    user.setLastLoginAt(new Timestamp(System.currentTimeMillis()));
                    user.setLoginCount(user.getLoginCount() + 1);
                    // Update segment based on login frequency
                    updateSegment(user);
                    userDAO.update(user);
                    // Update the session object so JSP shows fresh data
                    event.getSession().setAttribute("user", user);
                    log.info("[SessionListener] Login recorded for: " + user.getUsername()
                            + " | count=" + user.getLoginCount() + " | segment=" + user.getSegment());
                } catch (Exception ex) {
                    log.warning("[SessionListener] Could not update login stats: " + ex.getMessage());
                }
            }
        }
    }

    @Override
    public void attributeRemoved(HttpSessionBindingEvent event) {
        /* no-op */ }

    @Override
    public void attributeReplaced(HttpSessionBindingEvent event) {
        /* no-op */ }

    // ── Segment logic ─────────────────────────────────────────────────────────

    private void updateSegment(User user) {
        String tier = user.getTier();
        int count = user.getLoginCount();

        if ("Pro".equals(tier) && count >= 20) {
            user.setSegment("VIP");
        } else if (count >= 5) {
            user.setSegment("Active");
        } else {
            user.setSegment("New");
        }
    }

    /** Exposes active session count for admin dashboard */
    public static int getActiveSessions() {
        return activeSessions;
    }
}

package listener;

import dao.JPAUtil;
import jakarta.persistence.EntityManager;
import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import model.MarketingEvent;

import java.util.List;
import java.util.logging.Logger;

/**
 * AppStartupListener — initializes JPA and pre-loads MarketingEvents cache.
 */
@WebListener
public class AppStartupListener implements ServletContextListener {

    private static final Logger log = Logger.getLogger(AppStartupListener.class.getName());

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        log.info("[AppStartupListener] Initializing JPA...");
        try {
            // Force EMF initialization
            JPAUtil.getEntityManager().close();
            log.info("[AppStartupListener] JPA initialized OK.");

            // Pre-load marketing events
            EntityManager em = JPAUtil.getEntityManager();
            List<MarketingEvent> events = em.createQuery(
                    "SELECT e FROM MarketingEvent e ORDER BY e.eventDate", MarketingEvent.class)
                    .getResultList();
            em.close();

            ctx.setAttribute("marketingEvents", events);
            ctx.setAttribute("appName", "Rainfall Forecast System");
            ctx.setAttribute("appVersion", "2.0");
            log.info("[AppStartupListener] Loaded " + events.size() + " marketing events.");
        } catch (Exception ex) {
            log.severe("[AppStartupListener] Startup failed: " + ex.getMessage());
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        log.info("[AppStartupListener] Shutting down JPA...");
        JPAUtil.close();
    }
}

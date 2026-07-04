package filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import model.User;

import java.io.IOException;

/**
 * RoleFilter — Permits access to /admin/* only for Admin role.
 * Returns 403 for anyone else.
 */
@WebFilter(urlPatterns = { "/admin", "/admin/*" })
public class RoleFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // AuthFilter runs first, so user is guaranteed not null here — but defensive
        // check
        if (user == null || !"Admin".equals(user.getRole())) {
            req.getRequestDispatcher("/error403.jsp").forward(req, resp);
            return;
        }

        chain.doFilter(request, response);
    }
}

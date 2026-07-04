package filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;

/**
 * NoCacheFilter — Prevents browser from caching protected pages.
 * Applied to all protected URLs so that pressing the Back button after
 * logout does not reveal previously authenticated content.
 */
@WebFilter(urlPatterns = {
        "/dashboard", "/forecast", "/chatbot",
        "/cart", "/cart/*",
        "/requests", "/requests/*",
        "/profile",
        "/admin", "/admin/*"
})
public class NoCacheFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletResponse resp = (HttpServletResponse) response;
        resp.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);
        chain.doFilter(request, response);
    }
}

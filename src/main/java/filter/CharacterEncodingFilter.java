package filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;

import java.io.IOException;

/**
 * CharacterEncodingFilter — Forces UTF-8 encoding on every request/response.
 * Must run BEFORE any filter that reads request parameters (especially AuthFilter).
 * Prevents garbled Vietnamese characters in form inputs and responses.
 */
@WebFilter(urlPatterns = "/*", asyncSupported = true)
public class CharacterEncodingFilter implements Filter {

    private static final String ENCODING = "UTF-8";

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (request.getCharacterEncoding() == null) {
            request.setCharacterEncoding(ENCODING);
        }
        response.setCharacterEncoding(ENCODING);
        chain.doFilter(request, response);
    }
}

import connection.Dbconnection;
import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.*;

@WebFilter("/*") // Applies to all URLs
public class IPBlockFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String contextPath = req.getContextPath();
        String uri = req.getRequestURI();
        String path = uri.substring(contextPath.length());

        // Prevent infinite redirect loops and allow static assets on the block page
        if (path.equals("/IP_Block.jsp")
                || path.startsWith("/assets/")
                || path.equals("/favicon.ico")) {
            chain.doFilter(request, response);
            return;
        }

        String userIP = req.getRemoteAddr();

        try (Connection con = new Dbconnection().getConnection()) {
            if (con != null) {
                try (PreparedStatement ps = con.prepareStatement("SELECT 1 FROM block WHERE IP = ? LIMIT 1")) {
                    ps.setString(1, userIP);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
                            res.setHeader("Pragma", "no-cache");
                            res.setDateHeader("Expires", 0);
                            res.sendRedirect(contextPath + "/IP_Block.jsp");
                            return;
                        }
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        chain.doFilter(request, response);
    }

    @Override
    public void init(FilterConfig filterConfig) {}

    @Override
    public void destroy() {}
}

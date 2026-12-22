import connection.Dbconnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.UUID;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(urlPatterns = {"/AdminManage"})
public class AdminManageServlet extends HttpServlet {

    private static final Pattern ETH_ADDRESS = Pattern.compile("^0x[a-fA-F0-9]{40}$");

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);

        // Enforce admin authentication
        if (session == null || session.getAttribute("userName") == null) {
            HttpSession newSession = request.getSession(true);
            setFlash(newSession, "error", "Admin login is required.");
            response.sendRedirect("Admin_Log.jsp");
            return;
        }

        // Validate CSRF token
        String sessionToken = (String) session.getAttribute("adminCsrfToken");
        String requestToken = trim(request.getParameter("csrfToken"));
        if (sessionToken == null || !sessionToken.equals(requestToken)) {
            setFlash(session, "error", "Invalid or expired form token. Please try again.");
            response.sendRedirect("Admin_Manage.jsp");
            return;
        }

        String action = trim(request.getParameter("action"));

        try (Connection con = new Dbconnection().getConnection()) {
            if (con == null) {
                setFlash(session, "error", "Database connection unavailable.");
                response.sendRedirect("Admin_Manage.jsp");
                return;
            }

            switch (action) {
                case "add_blacklist":
                    handleAddBlacklist(con, request, session);
                    break;
                case "remove_blacklist":
                    handleRemoveAddress(con, "addr_blacklist", request, session, "Blacklist");
                    break;
                case "add_whitelist":
                    handleAddWhitelist(con, request, session);
                    break;
                case "remove_whitelist":
                    handleRemoveAddress(con, "addr_whitelist", request, session, "Whitelist");
                    break;
                case "unblock_ip":
                    handleUnblockIp(con, request, session);
                    break;
                case "toggle_user_flag":
                    handleToggleUserFlag(con, request, session);
                    break;
                default:
                    setFlash(session, "error", "Unknown management action.");
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            setFlash(session, "error", "Operation failed: " + e.getMessage());
        }

        // Rotate CSRF token safely or keep stable per session for multi-tab usability
        if (session.getAttribute("adminCsrfToken") == null) {
            session.setAttribute("adminCsrfToken", UUID.randomUUID().toString());
        }
        response.sendRedirect("Admin_Manage.jsp");
    }

    private void handleAddBlacklist(Connection con, HttpServletRequest req, HttpSession session)
            throws SQLException {
        String address = trim(req.getParameter("address"));
        String source = trim(req.getParameter("source"));
        String note = trim(req.getParameter("note"));

        if (!ETH_ADDRESS.matcher(address).matches()) {
            setFlash(session, "error", "Invalid Ethereum address. Expected 0x followed by 40 hex characters.");
            return;
        }
        if (source.isEmpty()) {
            source = "Admin";
        }

        if (addressExists(con, "addr_blacklist", address)) {
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE addr_blacklist SET source=?, note=? WHERE LOWER(address)=LOWER(?)")) {
                ps.setString(1, limit(source, 100));
                ps.setString(2, limit(note, 255));
                ps.setString(3, address);
                ps.executeUpdate();
            }
            setFlash(session, "success", "Updated existing blacklist entry for " + address + ".");
        } else {
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO addr_blacklist (address, source, note) VALUES (?, ?, ?)")) {
                ps.setString(1, address);
                ps.setString(2, limit(source, 100));
                ps.setString(3, limit(note, 255));
                ps.executeUpdate();
            }
            setFlash(session, "success", "Added " + address + " to the blacklist.");
        }

        // Remove conflicting whitelist entry if present
        try (PreparedStatement psDel = con.prepareStatement(
                "DELETE FROM addr_whitelist WHERE LOWER(address)=LOWER(?)")) {
            psDel.setString(1, address);
            psDel.executeUpdate();
        }
    }

    private void handleAddWhitelist(Connection con, HttpServletRequest req, HttpSession session)
            throws SQLException {
        String address = trim(req.getParameter("address"));
        String note = trim(req.getParameter("note"));

        if (!ETH_ADDRESS.matcher(address).matches()) {
            setFlash(session, "error", "Invalid Ethereum address. Expected 0x followed by 40 hex characters.");
            return;
        }

        if (addressExists(con, "addr_whitelist", address)) {
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE addr_whitelist SET note=? WHERE LOWER(address)=LOWER(?)")) {
                ps.setString(1, limit(note, 255));
                ps.setString(2, address);
                ps.executeUpdate();
            }
            setFlash(session, "success", "Updated existing whitelist entry for " + address + ".");
        } else {
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO addr_whitelist (address, note) VALUES (?, ?)")) {
                ps.setString(1, address);
                ps.setString(2, limit(note, 255));
                ps.executeUpdate();
            }
            setFlash(session, "success", "Added " + address + " to the whitelist.");
        }

        // Remove conflicting blacklist entry if present
        try (PreparedStatement psDel = con.prepareStatement(
                "DELETE FROM addr_blacklist WHERE LOWER(address)=LOWER(?)")) {
            psDel.setString(1, address);
            psDel.executeUpdate();
        }
    }

    private void handleRemoveAddress(Connection con, String tableName, HttpServletRequest req,
            HttpSession session, String label) throws SQLException {
        String address = trim(req.getParameter("address"));
        if (address.isEmpty()) {
            setFlash(session, "error", "Missing address.");
            return;
        }
        String sql = "DELETE FROM " + tableName + " WHERE LOWER(address)=LOWER(?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, address);
            int deleted = ps.executeUpdate();
            if (deleted > 0) {
                setFlash(session, "success", "Removed " + address + " from " + label + ".");
            } else {
                setFlash(session, "error", "Address not found in " + label + ".");
            }
        }
    }

    private void handleUnblockIp(Connection con, HttpServletRequest req, HttpSession session)
            throws SQLException {
        String ip = trim(req.getParameter("ip"));
        if (ip.isEmpty()) {
            setFlash(session, "error", "Missing IP address.");
            return;
        }
        try (PreparedStatement ps = con.prepareStatement("DELETE FROM block WHERE IP=?")) {
            ps.setString(1, ip);
            int deleted = ps.executeUpdate();
            if (deleted > 0) {
                setFlash(session, "success", "Unblocked IP address " + ip + ".");
            } else {
                setFlash(session, "error", "IP address not found in block list.");
            }
        }
    }

    private void handleToggleUserFlag(Connection con, HttpServletRequest req, HttpSession session)
            throws SQLException {
        String uidParam = trim(req.getParameter("userId"));
        String targetParam = trim(req.getParameter("flagged"));
        int userId;
        int flagged;
        try {
            userId = Integer.parseInt(uidParam);
            flagged = Integer.parseInt(targetParam) == 1 ? 1 : 0;
        } catch (NumberFormatException nfe) {
            setFlash(session, "error", "Invalid user flag parameters.");
            return;
        }

        try (PreparedStatement ps = con.prepareStatement(
                "UPDATE user_registration SET Flagged=? WHERE U_Id=?")) {
            ps.setInt(1, flagged);
            ps.setInt(2, userId);
            int updated = ps.executeUpdate();
            if (updated > 0) {
                setFlash(session, "success",
                        "User #" + userId + (flagged == 1 ? " flagged as suspicious." : " unflagged and restored."));
            } else {
                setFlash(session, "error", "User #" + userId + " not found.");
            }
        }
    }

    private boolean addressExists(Connection con, String tableName, String address) throws SQLException {
        String sql = "SELECT 1 FROM " + tableName + " WHERE LOWER(address)=LOWER(?) LIMIT 1";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, address);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static String limit(String s, int maxLen) {
        return s.length() <= maxLen ? s : s.substring(0, maxLen);
    }

    private static void setFlash(HttpSession session, String type, String message) {
        session.setAttribute("manageMsgType", type);
        session.setAttribute("manageMsg", message);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("Admin_Manage.jsp");
    }
}

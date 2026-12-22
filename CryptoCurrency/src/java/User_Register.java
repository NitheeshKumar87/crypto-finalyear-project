import connection.Dbconnection;
import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

@WebServlet(urlPatterns = {"/User_Register"})
@MultipartConfig(maxFileSize = 20 * 1024 * 1024) // 20 MB max profile image
public class User_Register extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);

        try {
            String userName = param(request, "User_Name");
            String email = param(request, "Email");
            String password = param(request, "Password");
            String mobileNumber = param(request, "Contact");
            String gender = param(request, "Gender");
            String state = param(request, "State");
            String city = param(request, "City");
            String currentLocation = param(request, "address");
            String lat = param(request, "lat");
            String lon = param(request, "long");
            String ipAddress = param(request, "ipaddress");

            if (ipAddress.isEmpty()) {
                ipAddress = request.getRemoteAddr();
            }

            if (email.isEmpty() || password.isEmpty() || userName.isEmpty()) {
                session.setAttribute("msg", "Name, email, and password are required.");
                response.sendRedirect("User_Register.jsp");
                return;
            }

            Part filePart = null;
            String contentType = request.getContentType();
            if (contentType != null && contentType.toLowerCase().startsWith("multipart/")) {
                for (Part p : request.getParts()) {
                    if (p.getSubmittedFileName() != null && !p.getSubmittedFileName().isEmpty() && p.getSize() > 0) {
                        filePart = p;
                        break;
                    }
                }
            }

            if (filePart == null || filePart.getSize() == 0) {
                session.setAttribute("msg", "Please upload a profile image file.");
                response.sendRedirect("User_Register.jsp");
                return;
            }

            try (Connection con = new Dbconnection().getConnection()) {
                if (con == null) {
                    session.setAttribute("msg", "Database connection unavailable.");
                    response.sendRedirect("User_Register.jsp");
                    return;
                }

                try (PreparedStatement st = con.prepareStatement("SELECT 1 FROM user_registration WHERE Email=?")) {
                    st.setString(1, email);
                    try (ResultSet rs = st.executeQuery()) {
                        if (rs.next()) {
                            session.setAttribute("msg", "User already exists. Please choose a different email.");
                            response.sendRedirect("User_Register.jsp");
                            return;
                        }
                    }
                }

                String insertSql = "INSERT INTO user_registration VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,'NO','0')";
                try (PreparedStatement stInsert = con.prepareStatement(insertSql);
                     InputStream fis = filePart.getInputStream()) {
                    stInsert.setInt(1, 0);
                    stInsert.setString(2, userName);
                    stInsert.setString(3, email);
                    stInsert.setString(4, password);
                    stInsert.setString(5, gender);
                    stInsert.setString(6, mobileNumber);
                    stInsert.setString(7, state);
                    stInsert.setString(8, city);
                    stInsert.setString(9, currentLocation);
                    stInsert.setString(10, lat);
                    stInsert.setString(11, lon);
                    stInsert.setString(12, ipAddress);
                    stInsert.setBlob(13, fis, filePart.getSize());

                    int result = stInsert.executeUpdate();
                    if (result > 0) {
                        session.setAttribute("msg", "Successfully registered. Wait for admin approval, then log in.");
                        response.sendRedirect("User_Login.jsp");
                    } else {
                        session.setAttribute("msg", "Registration failed. Please try again.");
                        response.sendRedirect("User_Register.jsp");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("msg", "Registration error: " + e.getMessage());
            response.sendRedirect("User_Register.jsp");
        }
    }

    private static String param(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v == null ? "" : v.trim();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    public String getServletInfo() {
        return "User registration servlet using standard Servlet 3.1 multipart upload.";
    }
}

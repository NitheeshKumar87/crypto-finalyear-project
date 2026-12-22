import connection.Dbconnection;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(urlPatterns = {"/User_Login"})
public class User_Login extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");
        HttpSession session = request.getSession(true);

        String email = request.getParameter("Email");
        if (email == null || email.trim().isEmpty() || "null".equalsIgnoreCase(email.trim())) {
            Object sessionEmail = session.getAttribute("email");
            email = (sessionEmail != null) ? sessionEmail.toString() : null;
        }
        String password = request.getParameter("password");
        String enteredOtp = request.getParameter("otp");

        if (email == null || email.trim().isEmpty() || password == null || password.isEmpty()) {
            session.setAttribute("msg", "Email and password are required.");
            response.sendRedirect("User_Login.jsp");
            return;
        }
        email = email.trim();

        // Retrieve OTP from session and validate safely
        Object otpObj = session.getAttribute("otp");
        if (otpObj == null) {
            session.setAttribute("msg", "OTP not found. Please request a new one.");
            response.sendRedirect("User_Login.jsp");
            return;
        }

        if (enteredOtp == null || enteredOtp.trim().isEmpty()) {
            session.setAttribute("msg", "Please enter the OTP code.");
            response.sendRedirect("User_Login.jsp");
            return;
        }

        int parsedOtp;
        try {
            parsedOtp = Integer.parseInt(enteredOtp.trim());
        } catch (NumberFormatException nfe) {
            session.setAttribute("msg", "Invalid OTP format. Please enter digits only.");
            response.sendRedirect("User_Login.jsp");
            return;
        }

        int sessionOtp = (Integer) otpObj;
        if (parsedOtp != sessionOtp) {
            handleFailedAttempt(request, response, session, "Invalid OTP code. Please try again.");
            return;
        }

        try (Connection con = new Dbconnection().getConnection()) {
            if (con == null) {
                session.setAttribute("msg", "Database connection unavailable. Please try again later.");
                response.sendRedirect("User_Login.jsp");
                return;
            }

            String query = "SELECT * FROM user_registration WHERE Email=? AND Password=?";
            try (PreparedStatement pst = con.prepareStatement(query)) {
                pst.setString(1, email);
                pst.setString(2, password);
                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) {
                        String status = rs.getString("status");

                        if ("Rejected".equalsIgnoreCase(status)) {
                            session.setAttribute("msg", "YOUR ACCOUNT IS REJECTED!");
                            response.sendRedirect("User_Login.jsp");
                        } else if ("No".equalsIgnoreCase(status)) {
                            session.setAttribute("msg", "Approval is required before login.");
                            response.sendRedirect("User_Login.jsp");
                        } else {
                            int id = rs.getInt("U_Id");
                            session.setAttribute("msg", "Successfully Logged In");
                            session.setAttribute("id", id);
                            session.setAttribute("Email", email);
                            session.removeAttribute("hitCounter");
                            session.removeAttribute("otp");
                            response.sendRedirect("User_Home.jsp");
                        }
                    } else {
                        handleFailedAttempt(request, response, session, "Email or password does not match!");
                    }
                }
            }
        } catch (Exception ex) {
            ex.printStackTrace();
            try (PrintWriter out = response.getWriter()) {
                session.setAttribute("msg", "Login error: " + ex.getMessage());
                response.sendRedirect("User_Login.jsp");
            }
        }
    }

    private void handleFailedAttempt(HttpServletRequest request, HttpServletResponse response,
                                     HttpSession session, String message) throws IOException {
        Integer hitsCount = (Integer) session.getAttribute("hitCounter");
        if (hitsCount == null) hitsCount = 0;
        hitsCount++;
        session.setAttribute("hitCounter", hitsCount);

        if (hitsCount > 3) {
            String ip = request.getRemoteAddr();
            try (Connection con = new Dbconnection().getConnection()) {
                if (con != null) {
                    String checkSql = "SELECT 1 FROM block WHERE IP = ? LIMIT 1";
                    boolean alreadyBlocked = false;
                    try (PreparedStatement checkStmt = con.prepareStatement(checkSql)) {
                        checkStmt.setString(1, ip);
                        try (ResultSet checkRs = checkStmt.executeQuery()) {
                            alreadyBlocked = checkRs.next();
                        }
                    }
                    if (!alreadyBlocked) {
                        try (PreparedStatement blockStmt = con.prepareStatement("INSERT INTO block (IP) VALUES (?)")) {
                            blockStmt.setString(1, ip);
                            blockStmt.executeUpdate();
                        }
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
            session.setAttribute("msg", "Too many failed attempts. Access blocked.");
            response.sendRedirect("IP_Block.jsp");
        } else {
            session.setAttribute("msg", message + " (Attempt " + hitsCount + " of 4)");
            response.sendRedirect("User_Login.jsp");
        }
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
        return "Customer login handler with OTP verification, admin approval check, and IP blocking.";
    }
}

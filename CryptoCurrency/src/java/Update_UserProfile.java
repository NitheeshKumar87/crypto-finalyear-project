import connection.Dbconnection;
import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/UpdateUserProfile")
@MultipartConfig(maxFileSize = 20 * 1024 * 1024) // 20 MB max image
public class Update_UserProfile extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("id") == null) {
            response.sendRedirect("error.jsp");
            return;
        }

        int sessionUserId = (Integer) session.getAttribute("id");
        String userIdParam = request.getParameter("U_Id");
        int userId = sessionUserId;
        if (userIdParam != null && !userIdParam.trim().isEmpty()) {
            try {
                userId = Integer.parseInt(userIdParam.trim());
            } catch (NumberFormatException ignored) {
                userId = sessionUserId;
            }
        }
        // Only allow updating the currently logged-in user's own profile
        if (userId != sessionUserId) {
            session.setAttribute("msg", "Unauthorized profile update attempt.");
            response.sendRedirect("User_Profile.jsp");
            return;
        }

        String userName = request.getParameter("User_Name");
        String email = request.getParameter("Email");
        String password = request.getParameter("Password");
        String address = request.getParameter("Address");
        String mobile = request.getParameter("Mobile");

        Part imagePart = null;
        String contentType = request.getContentType();
        if (contentType != null && contentType.toLowerCase().startsWith("multipart/")) {
            imagePart = request.getPart("Image");
        }
        boolean hasNewImage = (imagePart != null && imagePart.getSize() > 0);

        try (Connection con = new Dbconnection().getConnection()) {
            if (con == null) {
                session.setAttribute("msg", "Database connection unavailable.");
                response.sendRedirect("User_Profile.jsp");
                return;
            }

            int row;
            if (hasNewImage) {
                String query = "UPDATE user_registration SET User_Name=?, Email=?, Password=?, Address=?, Mobile_Number=?, Image=? WHERE U_Id=?";
                try (PreparedStatement ps = con.prepareStatement(query);
                     InputStream imgStream = imagePart.getInputStream()) {
                    ps.setString(1, userName);
                    ps.setString(2, email);
                    ps.setString(3, password);
                    ps.setString(4, address);
                    ps.setString(5, mobile);
                    ps.setBlob(6, imgStream, imagePart.getSize());
                    ps.setInt(7, userId);
                    row = ps.executeUpdate();
                }
            } else {
                String query = "UPDATE user_registration SET User_Name=?, Email=?, Password=?, Address=?, Mobile_Number=? WHERE U_Id=?";
                try (PreparedStatement ps = con.prepareStatement(query)) {
                    ps.setString(1, userName);
                    ps.setString(2, email);
                    ps.setString(3, password);
                    ps.setString(4, address);
                    ps.setString(5, mobile);
                    ps.setInt(6, userId);
                    row = ps.executeUpdate();
                }
            }

            if (row > 0) {
                if (email != null && !email.trim().isEmpty()) {
                    session.setAttribute("Email", email.trim());
                }
                session.setAttribute("msg", "Profile Updated Successfully!");
            } else {
                session.setAttribute("msg", "Profile update failed. No matching user found.");
            }
            response.sendRedirect("User_Profile.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("msg", "Error updating profile: " + e.getMessage());
            response.sendRedirect("User_Profile.jsp");
        }
    }
}

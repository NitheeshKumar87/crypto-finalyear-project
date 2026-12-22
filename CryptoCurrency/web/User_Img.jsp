<%@ page import="java.sql.*,java.io.*,connection.Dbconnection" %>
<%@ page contentType="image/jpeg" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%
    String idParam = request.getParameter("name");
    if (idParam == null || idParam.trim().isEmpty()) {
        idParam = request.getParameter("U_Id");
    }
    if (idParam == null || idParam.trim().isEmpty()) {
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        return;
    }

    int uid;
    try {
        uid = Integer.parseInt(idParam.trim());
    } catch (NumberFormatException nfe) {
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        return;
    }

    try (Connection con = new Dbconnection().getConnection()) {
        if (con == null) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            return;
        }
        try (PreparedStatement psmnt = con.prepareStatement("SELECT Image FROM user_registration WHERE U_Id = ?")) {
            psmnt.setInt(1, uid);
            try (ResultSet rs = psmnt.executeQuery()) {
                if (rs.next()) {
                    InputStream sImage = rs.getBinaryStream(1);
                    if (sImage != null) {
                        response.reset();
                        response.setContentType("image/jpeg");
                        byte[] buf = new byte[65536];
                        int size;
                        OutputStream os = response.getOutputStream();
                        while ((size = sImage.read(buf)) != -1) {
                            os.write(buf, 0, size);
                        }
                        os.flush();
                        return;
                    }
                }
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
    }
%>

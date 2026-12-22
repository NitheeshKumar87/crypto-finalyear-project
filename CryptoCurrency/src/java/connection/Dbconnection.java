package connection;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class Dbconnection {

    public Connection connection;

    public Dbconnection() {
        try {
            Class.forName("com.mysql.jdbc.Driver");
            String port = System.getenv("DB_PORT");
            String url = System.getenv("DB_URL");
            if (url == null || url.trim().isEmpty()) {
                url = "jdbc:mysql://localhost:" + ((port != null && !port.trim().isEmpty()) ? port.trim() : "3306") + "/blockchain_transaction";
            }
            String username = System.getenv("DB_USER");
            if (username == null || username.trim().isEmpty()) {
                username = "root";
            }
            String password = System.getenv("DB_PASSWORD");
            if (password == null) {
                password = "admin";
            }
            connection = DriverManager.getConnection(url, username, password);
        } catch (ClassNotFoundException | SQLException e) {
            e.printStackTrace();
        }
    }
     public Connection getConnection() {
        return connection;
    }

    public ResultSet Select(String query) {
        ResultSet rs = null;
        try {
             Statement stmt = connection.createStatement();
            rs = stmt.executeQuery(query);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rs;
    }

    public int insert(String query, Object... params) {
        int rowsAffected = 0;
        try {
            PreparedStatement pstmt = connection.prepareStatement(query);
            for (int i = 0; i < params.length; i++) {
                pstmt.setObject(i + 1, params[i]);
            }
            rowsAffected = pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rowsAffected;
    }

    public int update(String query, Object... params) throws SQLException {
        PreparedStatement pstmt = connection.prepareStatement(query);
        for (int i = 0; i < params.length; i++) {
            pstmt.setObject(i + 1, params[i]);
        }
        return pstmt.executeUpdate();
    }
    
    

    public void close() {
        try {
            if (connection != null) {
                connection.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}

import java.io.IOException;
import java.sql.*;
import java.util.Properties;
import javax.mail.*;
import javax.mail.internet.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/Send_Mail")
public class Send_Mail extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        SmtpConfig smtp = SmtpConfig.load(getServletContext());
        if (!smtp.isConfigured()) {
            System.out.println("[LOCAL-DEMO Send_Mail] SMTP not configured (set WEB-INF/smtp.properties or SMTP_* env vars). Skipping live email dispatch.");
            request.getSession().setAttribute("msg",
                    "Alert emails skipped: SMTP is not configured (see WEB-INF/smtp.properties.example).");
            response.sendRedirect("View_Transaction.jsp");
            return;
        }

        try (Connection conn = new connection.Dbconnection().getConnection()) {
            String sqlFlagged = "SELECT DISTINCT Sender_Address FROM transactions WHERE Flagged = 1";
            StringBuilder flaggedAddresses = new StringBuilder();
            try (PreparedStatement psFlagged = conn.prepareStatement(sqlFlagged);
                 ResultSet rsFlagged = psFlagged.executeQuery()) {
                while (rsFlagged.next()) {
                    flaggedAddresses.append(rsFlagged.getString("Sender_Address")).append(", ");
                }
            }
            if (flaggedAddresses.length() > 0) {
                flaggedAddresses.setLength(flaggedAddresses.length() - 2);
            }

            int sentCount = 0;
            String sqlUsers = "SELECT User_Name, Email FROM user_registration";
            try (PreparedStatement psUsers = conn.prepareStatement(sqlUsers);
                 ResultSet rsUsers = psUsers.executeQuery()) {
                while (rsUsers.next()) {
                    String email = rsUsers.getString("Email");
                    String userName = rsUsers.getString("User_Name");
                    sendAlertEmail(smtp, email, userName, flaggedAddresses.toString());
                    sentCount++;
                }
            }

            request.getSession().setAttribute("msg",
                    "Alert emails sent successfully to " + sentCount + " user(s).");
            response.sendRedirect("View_Transaction.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("msg", "Failed to send alert emails: " + e.getMessage());
            response.sendRedirect("View_Transaction.jsp");
        }
    }

    private void sendAlertEmail(SmtpConfig smtp, String recipient, String userName, String flaggedAddresses)
            throws Exception {
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", smtp.host);
        props.put("mail.smtp.port", smtp.port);
        props.put("mail.smtp.connectiontimeout", "5000");
        props.put("mail.smtp.timeout", "5000");

        final String from = smtp.user;
        final String password = smtp.password;

        Session session = Session.getInstance(props, new javax.mail.Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(from, password);
            }
        });

        Message message = new MimeMessage(session);
        message.setFrom(new InternetAddress(from, "CryptoCurrency"));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipient));
        message.setSubject("Alert: Do Not Transact With Flagged Accounts");

        String msgContent = "Hello " + userName + ",\n\n"
                + "We have detected flagged accounts in our system that may be involved in suspicious activity.\n"
                + "Please DO NOT transact with the following addresses:\n"
                + (flaggedAddresses.isEmpty() ? "(none currently)" : flaggedAddresses) + "\n\n"
                + "Your account is safe, but caution is advised when interacting with unknown addresses.\n\n"
                + "Stay safe,\nCryptoCurrency Team";

        message.setText(msgContent);
        Transport.send(message);
        System.out.println("[Send_Mail] Alert email sent successfully to " + recipient);
    }
}

import java.io.IOException;
import java.io.PrintWriter;
import java.util.Properties;
import javax.mail.*;
import javax.mail.internet.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/SendOTP")
public class SendOTP extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email");
        boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(request.getHeader("X-Requested-With"));

        if (email == null || email.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            if (isAjax) {
                writeJson(response, "ERROR", "Email is required.");
            } else {
                request.getSession().setAttribute("msg", "Email parameter is missing or empty.");
                response.sendRedirect("User_Login.jsp");
            }
            return;
        }
        email = email.trim();

        // Generate 6-digit OTP
        int otp = (int) (Math.random() * 900000) + 100000;

        // Store OTP and email in session
        HttpSession session = request.getSession(true);
        session.setAttribute("otp", otp);
        session.setAttribute("email", email);

        SmtpConfig smtp = SmtpConfig.load(getServletContext());
        boolean sent = false;
        String fallbackReason = null;

        if (!smtp.isConfigured()) {
            fallbackReason = "SMTP credentials not configured (WEB-INF/smtp.properties or env vars).";
        } else {
            try {
                sendEmail(smtp, email, otp);
                sent = true;
            } catch (MessagingException mex) {
                fallbackReason = "SMTP delivery failed: " + mex.getMessage();
                System.err.println("[SendOTP] " + fallbackReason);
            }
        }

        if (!sent) {
            // Local demo fallback so testing and live demos are never blocked
            System.out.println("[LOCAL-DEMO OTP] Email=" + email + " OTP=" + otp + " (" + fallbackReason + ")");
        }

        if (isAjax) {
            response.setStatus(HttpServletResponse.SC_OK);
            if (sent) {
                writeJson(response, "SENT", "OTP sent to " + email + ". Please check your inbox.");
            } else {
                writeJson(response, "DEMO_MODE",
                        "SMTP unavailable — local demo mode active. Check Tomcat logs for the generated OTP.");
            }
        } else {
            session.setAttribute("msg", sent
                    ? "OTP sent to " + email
                    : "Local demo mode: check Tomcat logs for the OTP.");
            response.sendRedirect("User_Login.jsp");
        }
    }

    private void sendEmail(SmtpConfig smtp, String recipient, int otp) throws MessagingException {
        Properties properties = new Properties();
        properties.put("mail.smtp.host", smtp.host);
        properties.put("mail.smtp.port", smtp.port);
        properties.put("mail.smtp.auth", "true");
        properties.put("mail.smtp.starttls.enable", "true");
        properties.put("mail.smtp.connectiontimeout", "5000");
        properties.put("mail.smtp.timeout", "5000");

        final String from = smtp.user;
        final String password = smtp.password;

        Session mailSession = Session.getInstance(properties, new javax.mail.Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(from, password);
            }
        });

        MimeMessage message = new MimeMessage(mailSession);
        message.setFrom(new InternetAddress(from));
        message.addRecipient(Message.RecipientType.TO, new InternetAddress(recipient));
        message.setSubject("Your OTP Code");
        message.setText("Hello User, your OTP is: " + otp);

        Transport.send(message);
        System.out.println("[SendOTP] OTP email sent successfully to " + recipient);
    }

    private void writeJson(HttpServletResponse response, String status, String message) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        String safeMsg = message.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ");
        try (PrintWriter out = response.getWriter()) {
            out.print("{\"status\":\"" + status + "\",\"message\":\"" + safeMsg + "\"}");
        }
    }
}

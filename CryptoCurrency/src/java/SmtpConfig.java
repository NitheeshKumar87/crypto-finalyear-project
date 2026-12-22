import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;
import javax.servlet.ServletContext;

public final class SmtpConfig {
    public final String host;
    public final String port;
    public final String user;
    public final String password;

    private SmtpConfig(String host, String port, String user, String password) {
        this.host = host;
        this.port = port;
        this.user = user;
        this.password = password;
    }

    public boolean isConfigured() {
        return !isBlankOrPlaceholder(host)
                && !isBlankOrPlaceholder(port)
                && !isBlankOrPlaceholder(user)
                && !isBlankOrPlaceholder(password);
    }

    private static boolean isBlankOrPlaceholder(String s) {
        if (s == null) return true;
        String t = s.trim();
        return t.isEmpty()
                || t.startsWith("YOUR_")
                || t.equalsIgnoreCase("CHANGE_ME")
                || t.contains("<")
                || t.contains(">");
    }

    public static SmtpConfig load(ServletContext ctx) {
        Properties props = new Properties();
        if (ctx != null) {
            try (InputStream in = ctx.getResourceAsStream("/WEB-INF/smtp.properties")) {
                if (in != null) {
                    props.load(in);
                }
            } catch (IOException ignored) {
                // Fall back to environment variables / demo mode
            }
        }
        String host = firstNonEmpty(System.getenv("SMTP_HOST"), props.getProperty("smtp.host"), "smtp.gmail.com");
        String port = firstNonEmpty(System.getenv("SMTP_PORT"), props.getProperty("smtp.port"), "587");
        String user = firstNonEmpty(System.getenv("SMTP_USER"), props.getProperty("smtp.user"), "");
        String password = firstNonEmpty(System.getenv("SMTP_PASSWORD"), props.getProperty("smtp.password"), "");
        return new SmtpConfig(host, port, user, password);
    }

    private static String firstNonEmpty(String envVal, String propVal, String fallback) {
        if (envVal != null && !envVal.trim().isEmpty()) return envVal.trim();
        if (propVal != null && !propVal.trim().isEmpty()) return propVal.trim();
        return fallback;
    }
}

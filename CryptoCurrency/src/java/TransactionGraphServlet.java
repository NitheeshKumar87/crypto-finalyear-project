import connection.Dbconnection;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/api/graph-data")
public class TransactionGraphServlet extends HttpServlet {

    private static class NodeInfo {
        String address;
        double sentEth = 0.0;
        double receivedEth = 0.0;
        int txCount = 0;
        int maxRisk = 0;
        boolean flagged = false;
        boolean blacklisted = false;
        boolean whitelisted = false;
        String note = "";
        Set<String> reasons = new LinkedHashSet<>();

        NodeInfo(String address) {
            this.address = address;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        boolean isUser = (session != null && session.getAttribute("id") != null);
        boolean isAdmin = (session != null && session.getAttribute("userName") != null);
        if (!isUser && !isAdmin) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.setContentType("application/json;charset=UTF-8");
            try (PrintWriter out = response.getWriter()) {
                out.print("{\"error\":\"Session required\"}");
            }
            return;
        }

        Map<String, NodeInfo> nodes = new LinkedHashMap<>();
        List<Map<String, Object>> edges = new ArrayList<>();

        try (Connection con = new Dbconnection().getConnection()) {
            if (con == null) {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                response.setContentType("application/json;charset=UTF-8");
                try (PrintWriter out = response.getWriter()) {
                    out.print("{\"error\":\"Database unavailable\"}");
                }
                return;
            }

            // Load blacklist
            Map<String, String> blacklist = new HashMap<>();
            try (PreparedStatement ps = con.prepareStatement("SELECT address, source, note FROM addr_blacklist");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String addr = rs.getString("address").toLowerCase();
                    String info = safe(rs.getString("source")) + (safe(rs.getString("note")).isEmpty() ? "" : ": " + safe(rs.getString("note")));
                    blacklist.put(addr, info.trim());
                }
            }

            // Load whitelist
            Map<String, String> whitelist = new HashMap<>();
            try (PreparedStatement ps = con.prepareStatement("SELECT address, note FROM addr_whitelist");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    whitelist.put(rs.getString("address").toLowerCase(), safe(rs.getString("note")));
                }
            }

            // Load transactions
            String sql = "SELECT T_Id, Sender_Address, Receiver_Address, ETH_Amount, USD_Amount, Date_Time, Risk_Score, Risk_Reasons, Flagged, Status "
                       + "FROM transactions ORDER BY T_Id ASC";
            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String sRaw = safe(rs.getString("Sender_Address"));
                    String rRaw = safe(rs.getString("Receiver_Address"));
                    if (sRaw.isEmpty() || rRaw.isEmpty()) continue;

                    String sKey = sRaw.toLowerCase();
                    String rKey = rRaw.toLowerCase();
                    double eth = parseDoubleSafe(rs.getString("ETH_Amount"));
                    double usd = parseDoubleSafe(rs.getString("USD_Amount"));
                    int risk = rs.getInt("Risk_Score");
                    boolean flag = rs.getInt("Flagged") == 1;
                    String reason = safe(rs.getString("Risk_Reasons"));
                    String status = safe(rs.getString("Status"));
                    String dt = safe(rs.getString("Date_Time"));

                    NodeInfo sn = nodes.computeIfAbsent(sKey, k -> new NodeInfo(sRaw));
                    NodeInfo rn = nodes.computeIfAbsent(rKey, k -> new NodeInfo(rRaw));

                    sn.sentEth += eth;
                    sn.txCount++;
                    rn.receivedEth += eth;
                    rn.txCount++;

                    if (risk > sn.maxRisk) sn.maxRisk = risk;
                    if (risk > rn.maxRisk) rn.maxRisk = risk;
                    if (flag) {
                        sn.flagged = true;
                        rn.flagged = true;
                    }
                    if (!reason.isEmpty()) {
                        sn.reasons.add(reason);
                        rn.reasons.add(reason);
                    }

                    Map<String, Object> edge = new LinkedHashMap<>();
                    edge.put("id", rs.getInt("T_Id"));
                    edge.put("source", sKey);
                    edge.put("target", rKey);
                    edge.put("eth", eth);
                    edge.put("usd", usd);
                    edge.put("risk", risk);
                    edge.put("flagged", flag || blacklist.containsKey(sKey) || blacklist.containsKey(rKey));
                    edge.put("status", status);
                    edge.put("date", dt);
                    edge.put("reasons", reason);
                    edges.add(edge);
                }
            }

            // Apply blacklist/whitelist flags (also include standalone entries if any)
            for (Map.Entry<String, String> e : blacklist.entrySet()) {
                NodeInfo n = nodes.computeIfAbsent(e.getKey(), k -> new NodeInfo(e.getKey()));
                n.blacklisted = true;
                n.flagged = true;
                n.maxRisk = Math.max(n.maxRisk, 100);
                if (!e.getValue().isEmpty()) n.note = e.getValue();
            }
            for (Map.Entry<String, String> e : whitelist.entrySet()) {
                NodeInfo n = nodes.computeIfAbsent(e.getKey(), k -> new NodeInfo(e.getKey()));
                n.whitelisted = true;
                if (!e.getValue().isEmpty() && n.note.isEmpty()) n.note = e.getValue();
            }

            response.setContentType("application/json;charset=UTF-8");
            try (PrintWriter out = response.getWriter()) {
                out.print("{\"nodes\":[");
                int i = 0;
                for (Map.Entry<String, NodeInfo> entry : nodes.entrySet()) {
                    if (i++ > 0) out.print(",");
                    NodeInfo n = entry.getValue();
                    out.print("{\"id\":\"" + esc(entry.getKey()) + "\""
                            + ",\"label\":\"" + esc(n.address) + "\""
                            + ",\"sentEth\":" + round6(n.sentEth)
                            + ",\"receivedEth\":" + round6(n.receivedEth)
                            + ",\"txCount\":" + n.txCount
                            + ",\"maxRisk\":" + n.maxRisk
                            + ",\"flagged\":" + n.flagged
                            + ",\"blacklisted\":" + n.blacklisted
                            + ",\"whitelisted\":" + n.whitelisted
                            + ",\"note\":\"" + esc(n.note) + "\""
                            + ",\"reasons\":\"" + esc(String.join("; ", n.reasons)) + "\"}");
                }
                out.print("],\"edges\":[");
                for (int j = 0; j < edges.size(); j++) {
                    if (j > 0) out.print(",");
                    Map<String, Object> ed = edges.get(j);
                    out.print("{\"id\":" + ed.get("id")
                            + ",\"source\":\"" + esc((String) ed.get("source")) + "\""
                            + ",\"target\":\"" + esc((String) ed.get("target")) + "\""
                            + ",\"eth\":" + round6((Double) ed.get("eth"))
                            + ",\"usd\":" + round2((Double) ed.get("usd"))
                            + ",\"risk\":" + ed.get("risk")
                            + ",\"flagged\":" + ed.get("flagged")
                            + ",\"status\":\"" + esc((String) ed.get("status")) + "\""
                            + ",\"date\":\"" + esc((String) ed.get("date")) + "\""
                            + ",\"reasons\":\"" + esc((String) ed.get("reasons")) + "\"}");
                }
                out.print("]}");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.setContentType("application/json;charset=UTF-8");
            try (PrintWriter out = response.getWriter()) {
                out.print("{\"error\":\"" + esc(e.getMessage()) + "\"}");
            }
        }
    }

    private static String safe(String s) {
        return s == null ? "" : s.trim();
    }

    private static double parseDoubleSafe(String s) {
        try {
            return (s == null || s.trim().isEmpty()) ? 0.0 : Double.parseDouble(s.trim());
        } catch (NumberFormatException e) {
            return 0.0;
        }
    }

    private static double round6(double v) {
        return Math.round(v * 1_000_000.0) / 1_000_000.0;
    }

    private static double round2(double v) {
        return Math.round(v * 100.0) / 100.0;
    }

    private static String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", " ")
                .replace("\r", " ")
                .replace("\t", " ");
    }
}

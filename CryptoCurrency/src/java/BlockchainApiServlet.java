import connection.Dbconnection;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.math.RoundingMode;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.HashSet;
import java.util.Set;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.json.JSONArray;
import org.json.JSONObject;

@WebServlet("/api/blockchain")
public class BlockchainApiServlet extends HttpServlet {

    private static final Pattern ETH_ADDR = Pattern.compile("^0x[a-fA-F0-9]{40}$");
    private static final BigDecimal WEI_PER_ETH = new BigDecimal("1000000000000000000");
    private static final BigDecimal WEI_PER_GWEI = new BigDecimal("1000000000");
    private static final DateTimeFormatter TS_FMT =
            DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss").withZone(ZoneId.systemDefault());
    private static final Deque<String> SNAPSHOT_STACK = new ArrayDeque<>();

    private String getRpcUrl() {
        String env = System.getenv("GANACHE_URL");
        return (env != null && !env.trim().isEmpty()) ? env.trim() : "http://127.0.0.1:7545";
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession(false);
        boolean isUser = (session != null && session.getAttribute("id") != null);
        boolean isAdmin = (session != null && session.getAttribute("userName") != null);
        if (!isUser && !isAdmin) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            writeJson(response, new JSONObject().put("error", "Session required"));
            return;
        }

        String rpcUrl = getRpcUrl();
        JSONObject out = new JSONObject();
        out.put("rpcUrl", rpcUrl);

        try {
            Set<String> blacklist = new HashSet<>();
            Set<String> whitelist = new HashSet<>();
            loadAddressTags(blacklist, whitelist);

            long chainId = parseHexLong(rpcCall(rpcUrl, "eth_chainId", new JSONArray()).getString("result"));
            long blockNumber = parseHexLong(rpcCall(rpcUrl, "eth_blockNumber", new JSONArray()).getString("result"));
            BigInteger gasPriceWei = parseHexBigInt(rpcCall(rpcUrl, "eth_gasPrice", new JSONArray()).getString("result"));
            BigDecimal gasPriceGwei = new BigDecimal(gasPriceWei).divide(WEI_PER_GWEI, 2, RoundingMode.HALF_UP);

            JSONArray rawAccounts = rpcCall(rpcUrl, "eth_accounts", new JSONArray()).getJSONArray("result");
            JSONArray accounts = new JSONArray();
            for (int i = 0; i < rawAccounts.length(); i++) {
                String addr = rawAccounts.getString(i);
                String lower = addr.toLowerCase();

                JSONArray balParams = new JSONArray().put(addr).put("latest");
                BigInteger balWei = parseHexBigInt(rpcCall(rpcUrl, "eth_getBalance", balParams).getString("result"));
                String balEth = new BigDecimal(balWei).divide(WEI_PER_ETH, 4, RoundingMode.HALF_UP).toPlainString();

                long nonce = parseHexLong(rpcCall(rpcUrl, "eth_getTransactionCount", balParams).getString("result"));

                String tag = "NORMAL";
                if (blacklist.contains(lower)) tag = "BLACKLISTED";
                else if (whitelist.contains(lower)) tag = "WHITELISTED";

                accounts.put(new JSONObject()
                        .put("index", i)
                        .put("address", addr)
                        .put("balanceEth", balEth)
                        .put("txCount", nonce)
                        .put("tag", tag));
            }

            // Fetch recent blocks (default up to 50; support ?limit=all up to 200)
            int maxBlocks = 50;
            String limitParam = request.getParameter("limit");
            if (limitParam != null && !limitParam.trim().isEmpty()) {
                if ("all".equalsIgnoreCase(limitParam.trim())) {
                    maxBlocks = 200;
                } else {
                    try {
                        maxBlocks = Math.max(1, Math.min(200, Integer.parseInt(limitParam.trim())));
                    } catch (NumberFormatException ignored) {}
                }
            }
            JSONArray blocks = new JSONArray();
            long minBlock = Math.max(0L, blockNumber - (maxBlocks - 1L));
            for (long b = blockNumber; b >= minBlock; b--) {
                String bHex = "0x" + Long.toHexString(b);
                JSONObject bResp = rpcCall(rpcUrl, "eth_getBlockByNumber", new JSONArray().put(bHex).put(true));
                if (bResp.isNull("result")) continue;
                JSONObject blk = bResp.getJSONObject("result");

                long ts = parseHexLong(blk.optString("timestamp", "0x0"));
                long gasUsed = parseHexLong(blk.optString("gasUsed", "0x0"));
                JSONArray rawTxs = blk.optJSONArray("transactions");
                JSONArray txs = new JSONArray();
                if (rawTxs != null) {
                    for (int j = 0; j < rawTxs.length(); j++) {
                        Object txObj = rawTxs.get(j);
                        if (!(txObj instanceof JSONObject)) continue;
                        JSONObject tx = (JSONObject) txObj;
                        BigInteger valWei = parseHexBigInt(tx.optString("value", "0x0"));
                        String valEth = new BigDecimal(valWei).divide(WEI_PER_ETH, 6, RoundingMode.HALF_UP)
                                .stripTrailingZeros().toPlainString();
                        String from = tx.optString("from", "");
                        String to = tx.isNull("to") ? "(Contract Creation)" : tx.optString("to", "");
                        boolean flagged = blacklist.contains(from.toLowerCase()) || blacklist.contains(to.toLowerCase());
                        txs.put(new JSONObject()
                                .put("hash", tx.optString("hash", ""))
                                .put("from", from)
                                .put("to", to)
                                .put("valueEth", valEth)
                                .put("flagged", flagged));
                    }
                }

                blocks.put(new JSONObject()
                        .put("number", b)
                        .put("hash", blk.optString("hash", ""))
                        .put("parentHash", blk.optString("parentHash", ""))
                        .put("timestamp", TS_FMT.format(Instant.ofEpochSecond(ts)))
                        .put("gasUsed", gasUsed)
                        .put("txCount", txs.length())
                        .put("transactions", txs));
            }

            out.put("connected", true);
            out.put("chainId", chainId);
            out.put("blockNumber", blockNumber);
            out.put("gasPriceGwei", gasPriceGwei.toPlainString());
            synchronized (SNAPSHOT_STACK) {
                out.put("revertibleCount", SNAPSHOT_STACK.size());
            }
            out.put("accounts", accounts);
            out.put("blocks", blocks);
            writeJson(response, out);

        } catch (Exception e) {
            out.put("connected", false);
            out.put("error", "Unable to reach Ganache RPC: " + e.getMessage());
            writeJson(response, out);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userName") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            writeJson(response, new JSONObject().put("ok", false).put("error", "Admin login required."));
            return;
        }

        String sessionToken = (String) session.getAttribute("adminCsrfToken");
        String requestToken = request.getParameter("csrfToken");
        if (sessionToken == null || !sessionToken.equals(requestToken)) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            writeJson(response, new JSONObject().put("ok", false).put("error", "Invalid CSRF token. Reload the page."));
            return;
        }

        String action = safeTrim(request.getParameter("action"));
        if ("mine_block".equals(action)) {
            try {
                String rpcUrl = getRpcUrl();
                // Save snapshot so demo blocks can be rolled back with Remove Last Block
                pushSnapshot(rpcUrl);
                JSONObject mineResp = rpcCall(rpcUrl, "evm_mine", new JSONArray());
                if (mineResp.has("error")) {
                    writeJson(response, new JSONObject().put("ok", false).put("error", mineResp.getJSONObject("error").optString("message", "RPC error")));
                    return;
                }
                long blockNumber = parseHexLong(rpcCall(rpcUrl, "eth_blockNumber", new JSONArray()).getString("result"));
                JSONObject bResp = rpcCall(rpcUrl, "eth_getBlockByNumber", new JSONArray().put("0x" + Long.toHexString(blockNumber)).put(false));
                JSONObject blk = bResp.getJSONObject("result");
                long ts = parseHexLong(blk.optString("timestamp", "0x0"));
                writeJson(response, new JSONObject()
                        .put("ok", true)
                        .put("action", "mine_block")
                        .put("blockNumber", blockNumber)
                        .put("hash", blk.optString("hash", ""))
                        .put("parentHash", blk.optString("parentHash", ""))
                        .put("timestamp", TS_FMT.format(Instant.ofEpochSecond(ts)))
                        .put("gasUsed", parseHexLong(blk.optString("gasUsed", "0x0"))));
            } catch (Exception e) {
                writeJson(response, new JSONObject().put("ok", false).put("error", e.getMessage()));
            }
            return;
        }

        if ("revert_block".equals(action)) {
            try {
                String snapId;
                synchronized (SNAPSHOT_STACK) {
                    snapId = SNAPSHOT_STACK.pollLast();
                }
                if (snapId == null) {
                    writeJson(response, new JSONObject()
                            .put("ok", false)
                            .put("error", "No added block to remove in this session. Add a block first (or restart Ganache to reset to Block #0)."));
                    return;
                }
                String rpcUrl = getRpcUrl();
                JSONObject revResp = rpcCall(rpcUrl, "evm_revert", new JSONArray().put(snapId));
                if (revResp.has("error") || !revResp.optBoolean("result", false)) {
                    writeJson(response, new JSONObject()
                            .put("ok", false)
                            .put("error", "Ganache revert failed for snapshot " + snapId + "."));
                    return;
                }
                long blockNumber = parseHexLong(rpcCall(rpcUrl, "eth_blockNumber", new JSONArray()).getString("result"));
                writeJson(response, new JSONObject()
                        .put("ok", true)
                        .put("action", "revert_block")
                        .put("blockNumber", blockNumber));
            } catch (Exception e) {
                writeJson(response, new JSONObject().put("ok", false).put("error", e.getMessage()));
            }
            return;
        }

        String from = safeTrim(request.getParameter("from"));
        String to = safeTrim(request.getParameter("to"));
        String amountStr = safeTrim(request.getParameter("ethAmount"));

        if (!ETH_ADDR.matcher(from).matches() || !ETH_ADDR.matcher(to).matches()) {
            writeJson(response, new JSONObject().put("ok", false).put("error", "Valid Ethereum addresses are required."));
            return;
        }

        BigDecimal ethAmount;
        try {
            ethAmount = new BigDecimal(amountStr);
            if (ethAmount.compareTo(BigDecimal.ZERO) <= 0 || ethAmount.compareTo(new BigDecimal("100")) > 0) {
                writeJson(response, new JSONObject().put("ok", false).put("error", "Amount must be between 0 and 100 ETH."));
                return;
            }
        } catch (NumberFormatException nfe) {
            writeJson(response, new JSONObject().put("ok", false).put("error", "Invalid ETH amount."));
            return;
        }

        try {
            BigInteger valueWei = ethAmount.multiply(WEI_PER_ETH).toBigInteger();
            JSONObject txObj = new JSONObject()
                    .put("from", from)
                    .put("to", to)
                    .put("value", "0x" + valueWei.toString(16));

            String rpcUrl = getRpcUrl();
            // Save snapshot so demo transactions can also be reverted during demo
            pushSnapshot(rpcUrl);
            JSONObject sendResp = rpcCall(rpcUrl, "eth_sendTransaction", new JSONArray().put(txObj));
            if (sendResp.has("error")) {
                writeJson(response, new JSONObject().put("ok", false).put("error", sendResp.getJSONObject("error").optString("message", "RPC error")));
                return;
            }
            String txHash = sendResp.getString("result");

            long blockNum = -1;
            long gasUsed = -1;
            JSONObject rcpResp = rpcCall(rpcUrl, "eth_getTransactionReceipt", new JSONArray().put(txHash));
            if (!rcpResp.isNull("result")) {
                JSONObject rcp = rcpResp.getJSONObject("result");
                blockNum = parseHexLong(rcp.optString("blockNumber", "0x0"));
                gasUsed = parseHexLong(rcp.optString("gasUsed", "0x0"));
            }

            writeJson(response, new JSONObject()
                    .put("ok", true)
                    .put("txHash", txHash)
                    .put("blockNumber", blockNum)
                    .put("gasUsed", gasUsed));
        } catch (Exception e) {
            writeJson(response, new JSONObject().put("ok", false).put("error", e.getMessage()));
        }
    }

    private void pushSnapshot(String rpcUrl) {
        try {
            JSONObject snapResp = rpcCall(rpcUrl, "evm_snapshot", new JSONArray());
            if (!snapResp.isNull("result")) {
                synchronized (SNAPSHOT_STACK) {
                    SNAPSHOT_STACK.addLast(snapResp.getString("result"));
                }
            }
        } catch (Exception ignored) {
            // Snapshot unavailable; mining still proceeds
        }
    }

    private void loadAddressTags(Set<String> blacklist, Set<String> whitelist) {
        try (Connection con = new Dbconnection().getConnection()) {
            if (con == null) return;
            try (PreparedStatement ps = con.prepareStatement("SELECT address FROM addr_blacklist");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String a = rs.getString(1);
                    if (a != null) blacklist.add(a.trim().toLowerCase());
                }
            }
            try (PreparedStatement ps = con.prepareStatement("SELECT address FROM addr_whitelist");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String a = rs.getString(1);
                    if (a != null) whitelist.add(a.trim().toLowerCase());
                }
            }
        } catch (Exception ignored) {
            // Blockchain explorer still renders even if DB tags fail
        }
    }

    private JSONObject rpcCall(String rpcUrl, String method, JSONArray params) throws IOException {
        JSONObject payload = new JSONObject()
                .put("jsonrpc", "2.0")
                .put("method", method)
                .put("params", params)
                .put("id", 1);

        byte[] body = payload.toString().getBytes(StandardCharsets.UTF_8);
        HttpURLConnection conn = (HttpURLConnection) new URL(rpcUrl).openConnection();
        conn.setRequestMethod("POST");
        conn.setConnectTimeout(4000);
        conn.setReadTimeout(6000);
        conn.setDoOutput(true);
        conn.setRequestProperty("Content-Type", "application/json");
        try (OutputStream os = conn.getOutputStream()) {
            os.write(body);
        }

        int code = conn.getResponseCode();
        try (BufferedReader br = new BufferedReader(new InputStreamReader(
                code >= 400 ? conn.getErrorStream() : conn.getInputStream(), StandardCharsets.UTF_8))) {
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) sb.append(line);
            JSONObject resp = new JSONObject(sb.toString());
            if (resp.has("error") && !"eth_sendTransaction".equals(method)) {
                throw new IOException(resp.getJSONObject("error").optString("message", "JSON-RPC error"));
            }
            return resp;
        } finally {
            conn.disconnect();
        }
    }

    private static BigInteger parseHexBigInt(String hex) {
        if (hex == null || hex.trim().isEmpty()) return BigInteger.ZERO;
        String clean = hex.trim().toLowerCase();
        if (clean.startsWith("0x")) clean = clean.substring(2);
        return clean.isEmpty() ? BigInteger.ZERO : new BigInteger(clean, 16);
    }

    private static long parseHexLong(String hex) {
        return parseHexBigInt(hex).longValue();
    }

    private static String safeTrim(String s) {
        return s == null ? "" : s.trim();
    }

    private static void writeJson(HttpServletResponse resp, JSONObject obj) throws IOException {
        try (PrintWriter out = resp.getWriter()) {
            out.print(obj.toString());
        }
    }
}

<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@page import="java.util.UUID"%>
<%@page import="connection.Dbconnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>
<%
    if (session.getAttribute("userName") == null) {
        session.setAttribute("msg", "Admin login required.");
        response.sendRedirect("Admin_Log.jsp");
        return;
    }

    String csrfToken = (String) session.getAttribute("adminCsrfToken");
    if (csrfToken == null || csrfToken.isEmpty()) {
        csrfToken = UUID.randomUUID().toString();
        session.setAttribute("adminCsrfToken", csrfToken);
    }

    String flashMsg = (String) session.getAttribute("manageMsg");
    String flashType = (String) session.getAttribute("manageMsgType");
    session.removeAttribute("manageMsg");
    session.removeAttribute("manageMsgType");

    List<String[]> blacklist = new ArrayList<>();
    List<String[]> whitelist = new ArrayList<>();
    List<String> blockedIps = new ArrayList<>();
    List<String[]> users = new ArrayList<>();
    int flaggedUserCount = 0;
    String dbError = null;

    try (Connection con = new Dbconnection().getConnection()) {
        if (con == null) {
            dbError = "Database connection unavailable.";
        } else {
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT address, source, note FROM addr_blacklist ORDER BY address ASC");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    blacklist.add(new String[]{
                        rs.getString("address"),
                        rs.getString("source"),
                        rs.getString("note")
                    });
                }
            }

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT address, note FROM addr_whitelist ORDER BY address ASC");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    whitelist.add(new String[]{
                        rs.getString("address"),
                        rs.getString("note")
                    });
                }
            }

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT DISTINCT IP FROM block ORDER BY IP ASC");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    blockedIps.add(rs.getString("IP"));
                }
            }

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT U_Id, User_Name, Email, Status, Flagged FROM user_registration ORDER BY U_Id ASC");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int flagVal = rs.getInt("Flagged");
                    if (flagVal == 1) flaggedUserCount++;
                    users.add(new String[]{
                        String.valueOf(rs.getInt("U_Id")),
                        rs.getString("User_Name"),
                        rs.getString("Email"),
                        rs.getString("Status"),
                        String.valueOf(flagVal)
                    });
                }
            }
        }
    } catch (Exception e) {
        dbError = "Error loading security data: " + e.getMessage();
    }
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta http-equiv="x-ua-compatible" content="ie=edge">
    <title>Security Management - CryptoCurrency</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="stylesheet" href="assets/css/bootstrap-5.0.0-alpha-1.min.css">
    <link rel="stylesheet" href="assets/css/LineIcons.2.0.css">
    <link rel="stylesheet" href="assets/css/animate.css">
    <link rel="stylesheet" href="assets/css/main.css">
    <style>
        .nav-item a { font-size: 15px !important; }
        .mgmt-section { padding: 36px 20px 70px; background: #f4f6f9; }
        .kpi-grid { display: flex; flex-wrap: wrap; gap: 16px; justify-content: center; margin-bottom: 26px; }
        .kpi-card {
            background: #fff; border-radius: 12px; padding: 16px 26px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.07); text-align: center; min-width: 170px;
        }
        .kpi-num { font-size: 28px; font-weight: 700; line-height: 1.1; }
        .kpi-label { font-size: 13px; color: #64748b; margin-top: 4px; }
        .panel-card {
            background: #fff; border-radius: 14px; padding: 24px;
            box-shadow: 0 4px 16px rgba(0,0,0,0.07); margin-bottom: 26px;
        }
        .panel-card h3 { font-size: 20px; margin-bottom: 16px; color: #1e293b; }
        .addr-mono { font-family: Consolas, monospace; font-size: 13px; word-break: break-all; }
        .inline-form { display: flex; flex-wrap: wrap; gap: 10px; margin-bottom: 16px; align-items: center; }
        .inline-form input[type="text"] {
            padding: 8px 12px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 14px;
        }
        .flash-banner {
            max-width: 1120px; margin: 0 auto 20px; padding: 12px 18px;
            border-radius: 10px; font-size: 14px; font-weight: 500;
        }
        .flash-success { background: #e8f5e9; color: #1b5e20; border-left: 5px solid #2e7d32; }
        .flash-error { background: #fdecea; color: #b71c1c; border-left: 5px solid #c62828; }
        .badge-pill {
            display: inline-block; padding: 3px 10px; border-radius: 999px;
            font-size: 12px; font-weight: 600;
        }
        .badge-safe { background: #dcfce7; color: #166534; }
        .badge-warn { background: #fef3c7; color: #92400e; }
        .badge-danger { background: #fee2e2; color: #991b1b; }
        table.mgmt-table { width: 100%; border-collapse: collapse; font-size: 14px; }
        table.mgmt-table th, table.mgmt-table td {
            padding: 10px 12px; border-bottom: 1px solid #e2e8f0; vertical-align: middle;
        }
        table.mgmt-table th { background: #0563db; color: #fff; font-weight: 600; }
        table.mgmt-table tr:nth-child(even) td { background: #f8fafc; }
        .btn-xs { padding: 4px 12px; font-size: 12px; border-radius: 6px; border: none; cursor: pointer; font-weight: 600; }
        .btn-danger-xs { background: #dc2626; color: #fff; }
        .btn-danger-xs:hover { background: #b91c1c; }
        .btn-success-xs { background: #16a34a; color: #fff; }
        .btn-success-xs:hover { background: #15803d; }
        .btn-primary-sm { background: #0563db; color: #fff; padding: 8px 18px; border-radius: 8px; border: none; font-size: 14px; font-weight: 600; cursor: pointer; }
        .btn-primary-sm:hover { background: #044fae; }
        .empty-row { text-align: center; color: #64748b; padding: 18px !important; }
    </style>
</head>
<body>
    <header class="header navbar-area">
        <div class="container" style="max-width:100%;">
            <nav class="navbar navbar-expand-lg">
                <a class="navbar-brand" href="Admin_Home.jsp"><h2 style="color:#fff;">CryptoCurrency</h2></a>
                <button class="navbar-toggler" type="button" data-toggle="collapse"
                        data-target="#navbarSupportedContent" aria-controls="navbarSupportedContent"
                        aria-expanded="false" aria-label="Toggle navigation">
                    <span class="toggler-icon"></span>
                    <span class="toggler-icon"></span>
                    <span class="toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse sub-menu-bar" id="navbarSupportedContent">
                    <ul id="nav" class="navbar-nav ml-auto">
                        <li class="nav-item"><a class="page-scroll" href="Admin_Home.jsp">Home</a></li>
                        <li class="nav-item"><a class="page-scroll" href="User_Approval.jsp">User Approval</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Transaction_List.jsp">Transaction List</a></li>
                        <li class="nav-item"><a class="page-scroll" href="View_Transaction.jsp">Flagged Txns</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Transaction_Graph.jsp">Graph</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Blockchain_Explorer.jsp">Blockchain</a></li>
                        <li class="nav-item"><a class="page-scroll" href="User_Details.jsp">User Details</a></li>
                        <li class="nav-item"><a class="page-scroll active" href="Admin_Manage.jsp">Manage</a></li>
                        <li class="nav-item"><a class="page-scroll" href="index.jsp">Log Out</a></li>
                    </ul>
                </div>
            </nav>
        </div>
    </header>

    <section class="hero-section" style="padding: 120px 0 40px;">
        <div class="container">
            <h1 class="text-white" style="text-align:center;">Admin Security Management Console</h1>
            <p class="text-white" style="text-align:center; opacity:0.9;">
                Manage blacklisted and whitelisted Ethereum addresses, unblock IPs, and review or reset flagged user accounts.
            </p>
        </div>
    </section>

    <section class="mgmt-section">
        <div class="container" style="max-width:1120px;">
            <% if (flashMsg != null) { %>
            <div class="flash-banner <%= "success".equals(flashType) ? "flash-success" : "flash-error" %>">
                <%= esc(flashMsg) %>
            </div>
            <% } %>
            <% if (dbError != null) { %>
            <div class="flash-banner flash-error"><%= esc(dbError) %></div>
            <% } %>

            <div class="kpi-grid">
                <div class="kpi-card">
                    <div class="kpi-num" style="color:#b91c1c;"><%= blacklist.size() %></div>
                    <div class="kpi-label">Blacklisted Addresses</div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-num" style="color:#15803d;"><%= whitelist.size() %></div>
                    <div class="kpi-label">Whitelisted Addresses</div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-num" style="color:#b45309;"><%= blockedIps.size() %></div>
                    <div class="kpi-label">Blocked IPs</div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-num" style="color:#dc2626;"><%= flaggedUserCount %></div>
                    <div class="kpi-label">Flagged Users</div>
                </div>
            </div>

            <!-- Blacklist Panel -->
            <div class="panel-card">
                <h3>Blacklisted Addresses</h3>
                <form action="AdminManage" method="post" class="inline-form">
                    <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                    <input type="hidden" name="action" value="add_blacklist">
                    <input type="text" name="address" placeholder="0x... (40 hex chars)" pattern="0x[a-fA-F0-9]{40}" style="flex:2; min-width:260px;" required>
                    <input type="text" name="source" placeholder="Source (e.g. Admin)" style="flex:1; min-width:130px;">
                    <input type="text" name="note" placeholder="Reason / note" style="flex:1.5; min-width:180px;">
                    <button type="submit" class="btn-primary-sm" style="background:#dc2626;">Add to Blacklist</button>
                </form>
                <div style="overflow-x:auto;">
                    <table class="mgmt-table">
                        <thead>
                            <tr><th>Address</th><th>Source</th><th>Note</th><th style="width:110px;">Action</th></tr>
                        </thead>
                        <tbody>
                        <% if (blacklist.isEmpty()) { %>
                            <tr><td colspan="4" class="empty-row">No blacklisted addresses.</td></tr>
                        <% } else { for (String[] row : blacklist) { %>
                            <tr>
                                <td class="addr-mono"><%= esc(row[0]) %></td>
                                <td><%= esc(row[1]) %></td>
                                <td><%= esc(row[2]) %></td>
                                <td>
                                    <form action="AdminManage" method="post" style="margin:0;">
                                        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                        <input type="hidden" name="action" value="remove_blacklist">
                                        <input type="hidden" name="address" value="<%= esc(row[0]) %>">
                                        <button type="submit" class="btn-xs btn-danger-xs">Remove</button>
                                    </form>
                                </td>
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Whitelist Panel -->
            <div class="panel-card">
                <h3>Whitelisted Addresses</h3>
                <form action="AdminManage" method="post" class="inline-form">
                    <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                    <input type="hidden" name="action" value="add_whitelist">
                    <input type="text" name="address" placeholder="0x... (40 hex chars)" pattern="0x[a-fA-F0-9]{40}" style="flex:2; min-width:260px;" required>
                    <input type="text" name="note" placeholder="Note (e.g. Verified merchant)" style="flex:2; min-width:200px;">
                    <button type="submit" class="btn-primary-sm" style="background:#16a34a;">Add to Whitelist</button>
                </form>
                <div style="overflow-x:auto;">
                    <table class="mgmt-table">
                        <thead>
                            <tr><th>Address</th><th>Note</th><th style="width:110px;">Action</th></tr>
                        </thead>
                        <tbody>
                        <% if (whitelist.isEmpty()) { %>
                            <tr><td colspan="3" class="empty-row">No whitelisted addresses.</td></tr>
                        <% } else { for (String[] row : whitelist) { %>
                            <tr>
                                <td class="addr-mono"><%= esc(row[0]) %></td>
                                <td><%= esc(row[1]) %></td>
                                <td>
                                    <form action="AdminManage" method="post" style="margin:0;">
                                        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                        <input type="hidden" name="action" value="remove_whitelist">
                                        <input type="hidden" name="address" value="<%= esc(row[0]) %>">
                                        <button type="submit" class="btn-xs btn-danger-xs">Remove</button>
                                    </form>
                                </td>
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Blocked IPs Panel -->
            <div class="panel-card">
                <h3>Blocked IP Addresses</h3>
                <div style="overflow-x:auto;">
                    <table class="mgmt-table">
                        <thead>
                            <tr><th>IP Address</th><th style="width:120px;">Action</th></tr>
                        </thead>
                        <tbody>
                        <% if (blockedIps.isEmpty()) { %>
                            <tr><td colspan="2" class="empty-row">No blocked IP addresses.</td></tr>
                        <% } else { for (String ip : blockedIps) { %>
                            <tr>
                                <td class="addr-mono"><%= esc(ip) %></td>
                                <td>
                                    <form action="AdminManage" method="post" style="margin:0;">
                                        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                        <input type="hidden" name="action" value="unblock_ip">
                                        <input type="hidden" name="ip" value="<%= esc(ip) %>">
                                        <button type="submit" class="btn-xs btn-success-xs">Unblock</button>
                                    </form>
                                </td>
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- User Flag Management Panel -->
            <div class="panel-card">
                <h3>User Flag Status</h3>
                <div style="overflow-x:auto;">
                    <table class="mgmt-table">
                        <thead>
                            <tr><th>ID</th><th>Name</th><th>Email</th><th>Approval</th><th>Risk Status</th><th style="width:120px;">Action</th></tr>
                        </thead>
                        <tbody>
                        <% if (users.isEmpty()) { %>
                            <tr><td colspan="6" class="empty-row">No registered users found.</td></tr>
                        <% } else { for (String[] u : users) {
                            boolean isFlagged = "1".equals(u[4]);
                            String status = u[3] == null ? "" : u[3];
                        %>
                            <tr>
                                <td><%= esc(u[0]) %></td>
                                <td><%= esc(u[1]) %></td>
                                <td><%= esc(u[2]) %></td>
                                <td>
                                    <span class="badge-pill <%= "Approved".equalsIgnoreCase(status) ? "badge-safe" : ("Rejected".equalsIgnoreCase(status) ? "badge-danger" : "badge-warn") %>">
                                        <%= esc("NO".equalsIgnoreCase(status) ? "Pending" : status) %>
                                    </span>
                                </td>
                                <td>
                                    <span class="badge-pill <%= isFlagged ? "badge-danger" : "badge-safe" %>">
                                        <%= isFlagged ? "Flagged" : "Clear" %>
                                    </span>
                                </td>
                                <td>
                                    <form action="AdminManage" method="post" style="margin:0;">
                                        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                        <input type="hidden" name="action" value="toggle_user_flag">
                                        <input type="hidden" name="userId" value="<%= esc(u[0]) %>">
                                        <input type="hidden" name="flagged" value="<%= isFlagged ? "0" : "1" %>">
                                        <button type="submit" class="btn-xs <%= isFlagged ? "btn-success-xs" : "btn-danger-xs" %>">
                                            <%= isFlagged ? "Unflag" : "Flag User" %>
                                        </button>
                                    </form>
                                </td>
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </section>

    <script src="assets/js/bootstrap.bundle-5.0.0.alpha-1-min.js"></script>
    <script src="assets/js/wow.min.js"></script>
    <script src="assets/js/main.js"></script>
</body>
</html>

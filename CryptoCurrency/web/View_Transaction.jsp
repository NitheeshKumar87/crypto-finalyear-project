<%-- 
    Document   : View_Transaction
    Created on : 10-Oct-2025, 15:36:30
    Author     : user
--%>

<%@page import="java.sql.SQLException"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="connection.Dbconnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta http-equiv="x-ua-compatible" content="ie=edge">
    <title>CryptoCurrency</title>
    <meta name="description" content="">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <link rel="stylesheet" href="assets/css/bootstrap-5.0.0-alpha-1.min.css">
    <link rel="stylesheet" href="assets/css/LineIcons.2.0.css">
    <link rel="stylesheet" href="assets/css/animate.css">
    <link rel="stylesheet" href="assets/css/main.css">
    <link rel="stylesheet" href="assets/css/view.css">

    <style>
          
            table {
                width: 90%;
                border-collapse: collapse;                
                margin-top: 20px;
                background: white;
                box-shadow: 0px 2px 5px rgba(0,0,0,0.2);
                margin-left: 66px;
            }
            th, td {
                padding: 10px;
                border: 1px solid #ccc;
                text-align: center;
            }
            th {
                background: #0563db;
                color: white;
            }
            tr:nth-child(even) {
                background: #f9f9f9;
            }
            .flagged {
                color: red;
                font-weight: bold;
            }
            .risk-badge {
                display: inline-block;
                padding: 3px 10px;
                border-radius: 999px;
                font-size: 12px;
                font-weight: 700;
                white-space: nowrap;
            }
            .risk-low { background: #dcfce7; color: #166534; }
            .risk-med { background: #fef3c7; color: #92400e; }
            .risk-high { background: #fee2e2; color: #991b1b; }
            .risk-reason { text-align: left; font-size: 13px; max-width: 260px; }
            .table-wrap { width: 95%; margin: 0 auto; overflow-x: auto; }
        </style>
</head>

<body>
    <!-- ========================= Header Start ========================= -->
    <header class="header navbar-area">
        <div class="container">
            <div class="row">
                <div class="col-lg-12">
                    <nav class="navbar navbar-expand-lg">
                        <a class="navbar-brand" href="index.html">
                            <h2 style="color:#fff;">CryptoCurrency</h2>
                        </a>
                        <button class="navbar-toggler" type="button" data-toggle="collapse"
                                data-target="#navbarSupportedContent" aria-controls="navbarSupportedContent"
                                aria-expanded="false" aria-label="Toggle navigation">
                            <span class="toggler-icon"></span>
                            <span class="toggler-icon"></span>
                            <span class="toggler-icon"></span>
                        </button>

                        <div class="collapse navbar-collapse sub-menu-bar" id="navbarSupportedContent">
                            <ul id="nav" class="navbar-nav ml-auto">
                                
                                <li class="nav-item">
                                    <a class="page-scroll" href="Transaction_List.jsp">Transaction List</a>
                                </li>
                                <li class="nav-item">
                                    <a class="page-scroll active" href="View_Transaction.jsp">Alert Message List</a>
                                </li>
                                <li class="nav-item">
                                    <a class="page-scroll" href="Blockchain_Explorer.jsp">Blockchain</a>
                                </li>
                                <li class="nav-item">
                                    <a class="page-scroll" href="Admin_Manage.jsp">Manage</a>
                                </li>
                                <li class="nav-item">
                                    <a class="page-scroll" href="index.jsp">Log Out</a>
                                </li>
                            </ul>
                        </div>
                    </nav>
                </div>
            </div>
        </div>
    </header>
    <!-- ========================= Header End ========================= -->

    <%
        String msg = (String) session.getAttribute("msg");
        if (msg != null) {
    %>
        <script>alert("<%=msg%>");</script>
    <%
        }
        session.removeAttribute("msg");
    %>

     <!-- ========================= hero-section start ========================= -->
    <section id="home" class="hero-section">
        <div class="shapes">
            <div class="shape shape-1"></div>
            <div class="shape shape-2"></div>
            <div class="shape shape-3"></div>
        </div>
        <div class="container">
            <div class="row align-items-center">
                <div class="col-xl-7 col-lg-7">
                    <div class="hero-content-wrapper">
                        <h1 class="text-white wow fadeInDown" data-wow-delay=".2s">
                            Empowering transparent crypto operations through blockchain verification.
                        </h1>
                        <p class="text-white wow fadeInLeft" data-wow-delay=".4s">
                            Every transaction is permanently logged on blockchain for unalterable transparency, 
                            helping you ensure safe digital transfers and spot irregular or fraudulent activity.
                        </p>
                    </div>
                </div>
                <div class="col-xl-5 col-lg-5">
                    <div class="hero-img">
                        <img src="assets/img/hero-img.svg" alt="" class="wow fadeInRight" data-wow-delay=".5s">
                    </div>
                </div>
            </div>
        </div>
    </section>
    <!-- ========================= hero-section end ========================= -->

    <h2 class="header-title" style="text-align:center; margin: 20px;">Flagged Transactions</h2>
    <div class="table-wrap">
    <table style="width:100%; margin-left:0;">
        <tr>
            <th>User Name</th>
            <th>User Mail</th>
            <th>Amount</th>
            <th>Date</th>
            <th>Status</th>
            <th>Risk Score</th>
            <th>Risk Reason</th>
            <th>Flagged</th>
        </tr>
    <%
        Dbconnection db = new Dbconnection();
        ResultSet transRs = null;
        try {
             String query = "SELECT sm.T_Id, sm.User_Id, sm.Sender_Address, sm.Receiver_Address, sm.Tx_Hash, sm.ETH_Amount, " +
                       "sm.Date_Time, sm.Risk_Score, sm.Risk_Reasons, sm.Status, sm.Flagged, u.User_Name, u.Email " +
                       "FROM transactions sm " +
                       "JOIN user_registration u ON u.U_Id = sm.User_Id " +
                       "ORDER BY sm.Date_Time ASC";
            transRs = db.Select(query);
            boolean hasData = false;

            while (transRs.next()) {
                hasData = true;
                int riskScore = transRs.getInt("Risk_Score");
                int flaggedVal = transRs.getInt("Flagged");
                String riskReasons = transRs.getString("Risk_Reasons");
                String riskClass = (flaggedVal == 1 || riskScore >= 70) ? "risk-high" : (riskScore >= 50 ? "risk-med" : "risk-low");
                String riskLabel = (flaggedVal == 1 || riskScore >= 70) ? "High" : (riskScore >= 50 ? "Medium" : "Low");
                String safeReasons = (riskReasons == null || riskReasons.trim().isEmpty()) ? "None" :
                    riskReasons.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    %>
                <tr>
                    <td><%= transRs.getString("User_Name") %></td>
                    <td><%= transRs.getString("Email") %></td>
                    <td><%= transRs.getDouble("ETH_Amount") %> ETH</td>
                    <td><%= transRs.getString("Date_Time") %></td>
                    <td><%= transRs.getString("Status") %></td>
                    <td><span class="risk-badge <%= riskClass %>"><%= riskScore %> (<%= riskLabel %>)</span></td>
                    <td class="risk-reason"><%= safeReasons %></td>
                    <td class="<%= (flaggedVal == 1 ? "flagged" : "") %>">
                        <%= (flaggedVal == 1 ? "Flagged" : "Normal") %>
                    </td>
                    
                </tr>
    <%
            }
            if (!hasData) {
    %>
                <tr><td colspan="8">No flagged transactions found!</td></tr>
    <%
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            if (transRs != null) transRs.close();
            db.close();
        }
    %>
    
    </table>
    </div>
    <br><br>
  <form action="Send_Mail" method="get">
      <input type="submit" value="Send Alerts to All Users" class="theme-btn theme-btn-2 wow fadeInRight" />     
</form>

       
    <br><br>

    <!-- ========================= footer start ========================= -->
    <footer class="footer pt-100 img-bg" style="background-image: url(assets/img/common-bg.jpg)">
        <div class="container">
            <div class="row">
                <div class="col-xl-4 col-lg-4 col-md-6">
                    <div class="footer-widget mb-60 wow fadeInLeft" data-wow-delay=".2s">
                        <a href="index.jsp" class="logo mb-40"><h2 style="color:#fff;">CryptoCurrency</h2></a>
                        <p class="mb-30">
                            Securing crypto ecosystems with blockchain-backed integrity. 
                            Our platform ensures visibility, safety, and accountability in every transaction.
                        </p>
                        <div class="footer-social-links">
                            <ul>
                                <li><a href="#"><i class="lni lni-facebook-filled"></i></a></li>
                                <li><a href="#"><i class="lni lni-twitter-filled"></i></a></li>
                                <li><a href="#"><i class="lni lni-linkedin-original"></i></a></li>
                                <li><a href="#"><i class="lni lni-instagram-original"></i></a></li>
                            </ul>
                        </div>
                    </div>
                </div>
                <div class="col-xl-2 col-lg-2 col-md-6">
                    <div class="footer-widget mb-60 wow fadeInUp" data-wow-delay=".4s">
                        <h4>Navigation</h4>
                        <ul class="footer-links">
                            <li><a href="#">Home</a></li>
                            <li><a href="#">About</a></li>
                            <li><a href="#">Services</a></li>
                            <li><a href="#">Team</a></li>
                            <li><a href="#">Contact</a></li>
                        </ul>
                    </div>
                </div>
                <div class="col-xl-3 col-lg-3 col-md-6">
                    <div class="footer-widget mb-60 wow fadeInUp" data-wow-delay=".6s">
                        <h4>What We Offer</h4>
                        <ul class="footer-links">
                            <li><a href="#">Secure Crypto Transactions</a></li>
                            <li><a href="#">Blockchain Data Validation</a></li>
                            <li><a href="#">Fraud Tracking & Alerts</a></li>
                            <li><a href="#">Transaction Monitoring</a></li>
                            <li><a href="#">Admin Analytics Dashboard</a></li>
                        </ul>
                    </div>
                </div>
                <div class="col-xl-3 col-lg-3 col-md-6">
                    <div class="footer-widget mb-60 wow fadeInRight" data-wow-delay=".8s">
                        <h4>Contact Info</h4>
                        <ul>
                            <li class="mb-30">
                                <p>Email: help@cryptoguardian.com <br>
                                   Phone: +91 90909 80808</p>
                            </li>
                            <li>
                                <p>Address: Tech Park Avenue, <br> Guindy, Chennai, 600032.</p>
                            </li>
                        </ul>
                    </div>
                </div>
            </div>               
        </div>
    </footer>
    <!-- ========================= footer end ========================= -->

    <!-- ========================= JS ========================= -->
    <script src="assets/js/bootstrap.bundle-5.0.0.alpha-1-min.js"></script>
    <script src="assets/js/wow.min.js"></script>
    <script src="assets/js/main.js"></script>
</body>
</html>

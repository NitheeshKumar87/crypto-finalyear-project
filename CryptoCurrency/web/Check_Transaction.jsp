<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="connection.Dbconnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html class="no-js" lang="">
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
    </head>
    <style>
    .wrapper {
      display: flex;
      justify-content: center;
      align-items: center;
      min-height: 50vh;   /* full screen height */
      background: #f4f6f9;
    }
    
    input[type="text"] {
      width: 100%;
      padding: 12px 15px;
      margin-bottom: 20px;
      border: 1px solid #ccc;
      border-radius: 8px;
      font-size: 16px;
      transition: all 0.3s ease;
    }

    input[type="text"]:focus {
      border-color: #007bff;
      outline: none;
      box-shadow: 0 0 5px rgba(0,123,255,0.3);
    }

    button {
      width: 100%;
      padding: 12px;
      font-size: 16px;
      font-weight: bold;
      border: none;
      border-radius: 25px;
      background: #007bff;
      color: white;
      cursor: pointer;
      transition: background 0.3s ease;
    }

    button:hover {
      background: #0056b3;
    }
    /* Card */
.card {
    background: #ffffff;
    padding: 30px;
    width: 420px;
    border-radius: 12px;
    box-shadow: 0 10px 25px rgba(0,0,0,0.08);
    text-align: center;
}

/* Title */
.card h2 {
    color: #1976d2;
    margin-bottom: 20px;
}

/* Input */
.card input[type="text"] {
    width: 100%;
    padding: 12px;
    border-radius: 8px;
    border: 1px solid #ccc;
    font-size: 14px;
    margin-bottom: 15px;
}

/* Button */
.card button {
    width: 100%;
    padding: 12px;
    background: #4fc3f7;
    color: #fff;
    border: none;
    border-radius: 8px;
    font-size: 15px;
    cursor: pointer;
    transition: background 0.3s;
}

.card button:hover {
    background: #0288d1;
}

/* Result Card */
.result-card {
    margin-top: 25px;
    padding: 20px;
    border-radius: 12px;
    text-align: center;
    box-shadow: 0 6px 15px rgba(0,0,0,0.08);
    font-size: 16px;
}

/* Status colors */
.safe-card {
    background: #e8f5e9;
    border-left: 6px solid #2e7d32;
    color: #2e7d32;
}

.moderate-card {
    background: #fff8e1;
    border-left: 6px solid #f9a825;
    color: #f9a825;
}

.unsafe-card {
    background: #fdecea;
    border-left: 6px solid #c62828;
    color: #c62828;
}

/* Score */
.score {
    font-size: 32px;
    font-weight: bold;
    margin-top: 10px;
}

    </style>
    <body>
 
         <%
                Integer id = (Integer) session.getAttribute("id");
                String name = (String) session.getAttribute("Email");

                if (id != null && name != null) {
                    try {
                       Dbconnection db = new Dbconnection();
                        ResultSet userResult = db.Select("SELECT * FROM user_registration WHERE U_Id='" + id + "' AND Email='" + name + "'");
                        if (userResult.next()) {
                            String userName = userResult.getString("User_Name");
                           
          %>
        <div class="preloader d-none">
            <div class="loader">
                <div class="ytp-spinner">
                    <div class="ytp-spinner-container">
                        <div class="ytp-spinner-rotator">
                            <div class="ytp-spinner-left">
                                <div class="ytp-spinner-circle"></div>
                            </div>
                            <div class="ytp-spinner-right">
                                <div class="ytp-spinner-circle"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <!-- preloader end -->

        <!-- ========================= header start ========================= -->
        <header class="header navbar-area">
            <div class="container" style="max-width:100%;">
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
                                        <a class="page-scroll" href="User_Home.jsp">Home</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Transaction.jsp">Transaction</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Transaction_History.jsp"> History</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Transaction_Graph.jsp"> Graph</a>
                                    </li>    
                                    <li class="nav-item">
                                        <a class="page-scroll active" href="Check_Transaction.jsp">Spam Check</a>
                                    </li>    
                                    <li class="nav-item">
                                        <a class="page-scroll" href="User_Profile.jsp">Profile</a>
                                    </li>    
                                     <li class="nav-item">
                                        <a class="page-scroll" href="index.jsp">Log Out</a>
                                    </li>    
                                </ul>
                            </div> <!-- navbar collapse -->
                        </nav> <!-- navbar -->

                    </div>
                </div> <!-- row -->
            </div> <!-- container -->        
        </header>
        <!-- ========================= header end ========================= -->

          
             <%
            String msg = (String) session.getAttribute("msg");
            if (msg != null) {
        %>
        <script> alert("<%=msg%>");</script>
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

        <div class="wrapper">
 <div class="card">
    <h2>Ethereum Address Risk Analysis</h2>
    <form method="post">
      <input type="text" name="address" placeholder="Enter Ethereum Address" required />
      <button type="submit">Check</button>
    </form>
  </div>
              </div>

   <%
String address = request.getParameter("address");
if (address != null && !address.trim().isEmpty()) {
    String addr = address.trim();
    try (Connection con = new Dbconnection().getConnection()) {
        boolean isBlacklisted = false;
        String blackSource = "", blackNote = "";
        try (PreparedStatement psB = con.prepareStatement(
                "SELECT source, note FROM addr_blacklist WHERE LOWER(address) = LOWER(?) LIMIT 1")) {
            psB.setString(1, addr);
            try (ResultSet rsB = psB.executeQuery()) {
                if (rsB.next()) {
                    isBlacklisted = true;
                    blackSource = rsB.getString("source") != null ? rsB.getString("source") : "";
                    blackNote = rsB.getString("note") != null ? rsB.getString("note") : "";
                }
            }
        }

        boolean isWhitelisted = false;
        String whiteNote = "";
        try (PreparedStatement psW = con.prepareStatement(
                "SELECT note FROM addr_whitelist WHERE LOWER(address) = LOWER(?) LIMIT 1")) {
            psW.setString(1, addr);
            try (ResultSet rsW = psW.executeQuery()) {
                if (rsW.next()) {
                    isWhitelisted = true;
                    whiteNote = rsW.getString("note") != null ? rsW.getString("note") : "";
                }
            }
        }

        if (isBlacklisted) {
            out.println(
                "<div class='result-card unsafe-card' style='max-width:520px;margin:20px auto;'>" +
                "<h3>NOT SAFE &mdash; BLACKLISTED</h3>" +
                "<div class='score'>100</div>" +
                "<p>Source: " + blackSource + (blackNote.isEmpty() ? "" : " | " + blackNote) + "</p>" +
                "</div>"
            );
        } else {
            String query = "SELECT Risk_Score, Risk_Reasons, Flagged FROM transactions " +
                           "WHERE LOWER(Sender_Address) = LOWER(?) OR LOWER(Receiver_Address) = LOWER(?) " +
                           "ORDER BY Risk_Score DESC, T_Id DESC LIMIT 1";
            try (PreparedStatement ps = con.prepareStatement(query)) {
                ps.setString(1, addr);
                ps.setString(2, addr);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        int score = rs.getInt("Risk_Score");
                        int flagged = rs.getInt("Flagged");
                        String reasons = rs.getString("Risk_Reasons");
                        if (reasons == null) reasons = "";

                        if (isWhitelisted && flagged == 0 && score < 50) {
                            out.println(
                                "<div class='result-card safe-card' style='max-width:520px;margin:20px auto;'>" +
                                "<h3>SAFE &mdash; WHITELISTED</h3>" +
                                "<div class='score'>" + score + "</div>" +
                                (whiteNote.isEmpty() ? "" : "<p>" + whiteNote + "</p>") +
                                "</div>"
                            );
                        } else if (flagged == 1 || score >= 75) {
                            out.println(
                                "<div class='result-card unsafe-card' style='max-width:520px;margin:20px auto;'>" +
                                "<h3>NOT SAFE</h3>" +
                                "<div class='score'>" + score + "</div>" +
                                (reasons.isEmpty() ? "" : "<p>" + reasons + "</p>") +
                                "</div>"
                            );
                        } else if (score >= 50) {
                            out.println(
                                "<div class='result-card moderate-card' style='max-width:520px;margin:20px auto;'>" +
                                "<h3>MODERATE RISK</h3>" +
                                "<div class='score'>" + score + "</div>" +
                                (reasons.isEmpty() ? "" : "<p>" + reasons + "</p>") +
                                "</div>"
                            );
                        } else {
                            out.println(
                                "<div class='result-card safe-card' style='max-width:520px;margin:20px auto;'>" +
                                "<h3>SAFE ADDRESS" + (isWhitelisted ? " (WHITELISTED)" : "") + "</h3>" +
                                "<div class='score'>" + score + "</div>" +
                                (whiteNote.isEmpty() ? "" : "<p>" + whiteNote + "</p>") +
                                "</div>"
                            );
                        }
                    } else if (isWhitelisted) {
                        out.println(
                            "<div class='result-card safe-card' style='max-width:520px;margin:20px auto;'>" +
                            "<h3>SAFE &mdash; WHITELISTED</h3>" +
                            "<div class='score'>0</div>" +
                            (whiteNote.isEmpty() ? "" : "<p>" + whiteNote + "</p>") +
                            "</div>"
                        );
                    } else {
                        out.println("<p style='text-align:center;margin:20px;'>No blacklist, whitelist, or transaction history found for this address.</p>");
                    }
                }
            }
        }
    } catch (Exception e) {
        out.println("<p style='color:red;text-align:center;'>Error: " + e.getMessage() + "</p>");
    }
}
%>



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

     
        <%              }


} catch (Exception e) {
                    out.println("Error: " + e.getMessage());
                }
            } else {
                session.setAttribute("msg", "Session Out Please Login");
                response.sendRedirect("error.jsp");
            }
        %>
        

        <!-- ========================= scroll-top ========================= -->
        <a href="#" class="scroll-top">
            <i class="lni lni-chevron-up"></i>
        </a>

        <!-- ========================= JS here ========================= -->
        <script src="assets/js/bootstrap.bundle-5.0.0.alpha-1-min.js"></script>
        <script src="assets/js/wow.min.js"></script>
        <script src="assets/js/main.js"></script>
    </body>
</html>
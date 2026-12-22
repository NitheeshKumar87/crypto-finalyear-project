<%-- 
    Document   : User_Home
    Created on : 21 Aug, 2025, 6:23:10 PM 

--%>

<%@page import="java.sql.SQLException"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.net.Inet4Address"%>
<%@page import="java.net.InetAddress"%>
<%@page import="java.net.NetworkInterface"%>
<%@page import="java.util.Enumeration"%>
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
        
         <script>
            async function connectMetaMask() {
                if (typeof window.ethereum !== 'undefined') {
                    try {
                        // Request account access
                        const accounts = await window.ethereum.request({ method: 'eth_requestAccounts' });
                        console.log("Connected account:", accounts[0]);

                        // Display connected account
                        document.getElementById("metaMaskStatus").innerHTML = "Connected: " + accounts[0];
                    } catch (error) {
                        console.error("Error connecting to MetaMask:", error);
                        document.getElementById("metaMaskStatus").innerHTML = "Connection failed!";
                    }
                } else {
                    alert("MetaMask is not installed. Please install MetaMask and try again.");
                    document.getElementById("metaMaskStatus").innerHTML = "MetaMask not detected!";
                }
            }

            // Connect MetaMask on page load/refresh
            window.onload = connectMetaMask;
        </script>
    </head>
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
            <div class="container" style="max-width: 100%">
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
                                        <a class="page-scroll active" href="User_Home.jsp">Home</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Transaction.jsp">Transaction</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Transaction_History.jsp"> History</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Check_Transaction.jsp">Check Address</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Transaction_Graph.jsp">Graph</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Blockchain_Explorer.jsp">Blockchain</a>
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


       <!-- ========================= about-section start ========================= -->
    <section id="about" class="about-section pt-150 pb-20">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-xl-6 col-lg-6">
                    <div class="about-img mb-30">
                        <img src="assets/img/about-img.svg" alt="image" class="wow fadeInLeft" data-wow-delay=".4s">
                    </div>
                </div>
                <div class="col-xl-6 col-lg-6">
                    <div class="about-content mb-30">
                        <div class="section-title mb-40">
                            <h2 class="wow fadeInUp" data-wow-delay=".2s">Who We Are</h2>
                        </div>
                        <p class="mb-15 wow fadeInUp" data-wow-delay=".4s">
                            CryptoCurrency is built to redefine digital asset security. 
                            By combining blockchain validation with intelligent monitoring, 
                            we provide users a tamper-proof and traceable platform for all crypto activities.
                        </p>
                        <p class="mb-35 wow fadeInUp" data-wow-delay=".6s">
                            Our mission is to safeguard your virtual transactions through real-time verification, 
                            anomaly detection, and transparent record-keeping—ensuring every movement of digital currency 
                            is accountable and protected from manipulation.
                        </p>
                        <a href="#" class="theme-btn theme-btn-2 wow fadeInRight" data-wow-delay=".8s">Explore More</a>
                    </div>
                </div>
            </div>
        </div>
    </section>
    <!-- ========================= about-section end ========================= -->

        <%
            // Function to get user IP address
            String userIP = "Unknown";
            try {
                Enumeration<NetworkInterface> interfaces = NetworkInterface.getNetworkInterfaces();
                while (interfaces.hasMoreElements()) {
                    NetworkInterface iface = interfaces.nextElement();
                    Enumeration<InetAddress> addresses = iface.getInetAddresses();
                    while (addresses.hasMoreElements()) {
                        InetAddress addr = addresses.nextElement();
                        if (!addr.isLoopbackAddress() && addr instanceof Inet4Address) {
                            userIP = addr.getHostAddress();
                            break;
                        }
                    }
                }

            } catch (Exception e) {
                e.printStackTrace();
            }

            // Database connection
           

            try {
                String query = "SELECT 1 FROM block WHERE ip = ? LIMIT 1"; // check if IP exists
                PreparedStatement ps = db.connection.prepareStatement(query);
                ps.setString(1, userIP);
                ResultSet rs = ps.executeQuery();

                if (rs.next()) { // If a record exists
                    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
                    response.setHeader("Pragma", "no-cache");
                    response.setDateHeader("Expires", 0);

                    response.sendRedirect("IP_Block.jsp"); // redirect to block page
                }

                rs.close();
                ps.close();
            } catch (SQLException e) {
                e.printStackTrace();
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
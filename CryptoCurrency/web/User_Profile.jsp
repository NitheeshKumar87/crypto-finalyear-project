<%-- 
    Document   : User_Profile
    Created on : 29 Aug, 2025
--%>

<%@page import="java.sql.SQLException"%>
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
        <link rel="stylesheet" href="assets/css/form.css">   
    </head>
    <body>
    <%
        Integer id = (Integer) session.getAttribute("id");
        String email = (String) session.getAttribute("Email");

        if (id != null && email != null) {
            try {
                Dbconnection db = new Dbconnection();
                ResultSet rs = db.Select("SELECT * FROM user_registration WHERE U_Id='" + id + "'");
                if (rs.next()) {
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
                                        <a class="page-scroll" href="User_Home.jsp">Home</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Transaction.jsp">Transaction</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Transaction_History.jsp"> History</a>
                                    </li>
                                       
                                    <li class="nav-item">
                                        <a class="page-scroll active" href="User_Profile.jsp">Profile</a>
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
 <br><br>
  <h2 class="header-title">Edit Your Profile</h2>
<div class="formbold-main-wrapper">
    <div class="formbold-form-wrapper">
        <form action="UpdateUserProfile" method="POST" enctype="multipart/form-data">
            
            <!-- Hidden User ID -->
            <input type="hidden" name="U_Id" value="<%=rs.getInt("U_Id")%>">

            <!-- Current Profile Picture -->
            <div class="formbold-mb-3" style="text-align:center;">
                <img src="User_Img.jsp?name=<%=rs.getInt("U_Id")%>&t=<%=System.currentTimeMillis()%>"
                     alt="Profile Picture"
                     style="width:120px;height:120px;object-fit:cover;border-radius:50%;border:3px solid #0563db;" />
            </div>

            <!-- Optional New Profile Image -->
            <div class="formbold-mb-3">
                <div>
                    <label for="profileImage" class="formbold-form-label">Update Profile Image (optional):</label>
                    <input type="file" id="profileImage" name="Image" accept="image/*" class="formbold-form-input">
                </div>
            </div>

            <!-- User Name -->
            <div class="formbold-mb-3">
                <div>
                    <label for="name" class="formbold-form-label">User Name:</label>
                    <input type="text" id="name" name="User_Name" 
                           value="<%=rs.getString("User_Name")%>" 
                           class="formbold-form-input" required>
                </div>
            </div>

            <!-- Email -->
            <div class="formbold-mb-3">
                <div>
                    <label for="email" class="formbold-form-label">Email:</label>
                    <input type="email" id="email" name="Email" 
                           value="<%=rs.getString("Email")%>" 
                           class="formbold-form-input" readonly>
                </div>
            </div>

            <!-- Password -->
            <div class="formbold-mb-3">
                <div>
                    <label for="password" class="formbold-form-label">Password:</label>
                    <input type="password" id="password" name="Password" 
                           value="<%=rs.getString("Password")%>" 
                           class="formbold-form-input" required>
                </div>
            </div>

            <!-- Address -->
            <div class="formbold-mb-3">
                <div>
                    <label for="address" class="formbold-form-label">Address:</label>
                    <input type="text" id="address" name="Address" 
                           value="<%=rs.getString("Address")%>" 
                           class="formbold-form-input" required>
                </div>
            </div>

            <!-- Mobile Number -->
            <div class="formbold-mb-3">
                <div>
                    <label for="mobile" class="formbold-form-label">Mobile Number:</label>
                    <input type="number" id="mobile" name="Mobile" 
                           value="<%=rs.getString("Mobile_Number")%>" 
                           class="formbold-form-input" required>
                </div>
            </div>

            <!-- Submit Button -->
            <button type="submit" class="formbold-btn">Update Profile</button>
        </form>
    </div>
</div>

        
               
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
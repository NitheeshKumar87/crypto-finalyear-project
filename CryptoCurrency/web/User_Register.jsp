<%-- 
    Document   : User_Register
    Created on : 20 Aug, 2025, 3:54:15 PM
    
--%>


<%@page import="java.net.InetAddress"%>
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
        
        
        <script src="https://api.tomtom.com/maps-sdk-for-web/cdn/5.x/5.64.0/services/services-web.min.js"></script>
    <script src="js/location.js"></script>  
    </head>
    <body>
       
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
                        <a class="navbar-brand" href="index.jsp">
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
                                    <a class="page-scroll" href="index.jsp">Home</a>
                                </li>
                                <li class="nav-item">
                                    <a class="page-scroll active" href="User_Register.jsp">User Register</a>
                                </li>
                                <li class="nav-item">
                                    <a class="page-scroll" href="User_Login.jsp">User Login</a>
                                </li>
                                
                                <li class="nav-item">
                                    <a class="page-scroll" href="Admin_Log.jsp">Admin Login</a>
                                </li>
                            </ul>
                        </div>
                    </nav>
                </div>
            </div>
        </div>
    </header>
        <!-- ========================= header end ========================= -->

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
        <h2 class="header-title">User Register</h2>
        <div class="formbold-main-wrapper">
            <div class="formbold-form-wrapper">
                <form action="User_Register" method="POST" enctype="multipart/form-data">
                    <!-- User Name -->
                    <div class="formbold-mb-3">
                        <div>
                            <label for="name" class="formbold-form-label">User Name:</label>
                            <input type="text" id="name" name="User_Name" placeholder="Enter your name" class="formbold-form-input" required>
                        </div>
                    </div>

                    <!-- Email -->
                    <div class="formbold-mb-3">
                        <div>
                            <label for="email" class="formbold-form-label">Email:</label>
                            <input type="email" id="email" name="Email" placeholder="Enter your email" class="formbold-form-input" required>
                        </div>
                    </div>

                    <!-- Password -->
                    <div class="formbold-mb-3">
                        <div>
                            <label for="password" class="formbold-form-label">Password:</label>
                            <input type="password" id="password" name="Password" placeholder="Enter your password" class="formbold-form-input" required>
                        </div>
                    </div>

                    <!-- Contact Number -->
                    <div class="formbold-mb-3">
                        <div>
                            <label for="contact" class="formbold-form-label">Contact Number:</label>
                            <input type="text" id="contact" name="Contact" placeholder="Enter your contact number" class="formbold-form-input" required>
                        </div>
                    </div>
                    
                    <div class="formbold-mb-3">
                    <label for="gender" class="formbold-form-label">Gender:</label>
                    <select id="gender" name="Gender" class="formbold-form-input" required>
                        <option value="" disabled selected>Select your gender</option>
                        <option value="Male">Male</option>
                        <option value="Female">Female</option>
                        <option value="Other">Other</option>
                    </select>
                </div>

                    <!-- State -->
                    <div class="formbold-mb-3">
                        <div>
                            <label for="state" class="formbold-form-label">State:</label>
                            <input type="text" id="state" name="State" placeholder="Enter your State" class="formbold-form-input" required>
                        </div>
                    </div>

                    <!-- City -->
                    <div class="formbold-mb-3">
                        <div>
                            <label for="city" class="formbold-form-label">City:</label>
                            <input type="text" id="city" name="City" placeholder="Enter your City" class="formbold-form-input" required>
                        </div>
                    </div>

                    <!-- Address -->
                    <div class="formbold-mb-3">
                        <div>
                                <label for="firstname" class="formbold-form-label"> Address</label>
                                <input type="text" value="" name="address" id="loc1"  placeholder="Enter your Address" class="formbold-form-input" required />
                            </div>
                    </div>
                    <input type="hidden" name="lat" id="lat" />
                    <input type="hidden" name="long" id="lan"/>
                    
                     <div class="formbold-mb-3">
                        <div>
                            <label for="city" class="formbold-form-label">Ip Address:</label>
                           <input type="text" class="form-control" name="ipaddress"  id="firstname" placeholder="ipaddress" class="formbold-form-input" value="<%=InetAddress.getLocalHost().getHostAddress() %>" readonly><br>
                        </div>
                    </div>
                    <!-- Profile Picture -->
                    <div class="formbold-mb-3">
                        <div>
                            <label for="profile" class="formbold-form-label">Profile Picture:</label>
                            <input type="file" id="profile" name="image" class="formbold-form-file">
                        </div>
                    </div>

                    <!-- Submit Button -->
                    <button type="submit" class="formbold-btn">Create Account</button>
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



        <!-- ========================= scroll-top ========================= -->
        <a href="#" class="scroll-top">
            <i class="lni lni-chevron-up"></i>
        </a>

        <!-- ========================= JS here ========================= -->
        <script src="assets/js/bootstrap.bundle-5.0.0.alpha-1-min.js"></script>
        <script src="assets/js/contact-form.js"></script>
        <script src="assets/js/wow.min.js"></script>
        <script src="assets/js/main.js"></script>
        
        
                         <script  src="https://maps.googleapis.com/maps/api/js?key=YOUR_GOOGLE_MAPS_API_KEY&callback=showlocation"
  type="text/javascript"></script>   
    </body>
</html>


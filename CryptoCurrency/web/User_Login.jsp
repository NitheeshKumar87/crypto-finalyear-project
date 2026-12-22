<%-- 
    Document   : User_Login
    Created on : 21 Aug, 2025, 12:36:41 PM
--%>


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
                                    <a class="page-scroll" href="User_Register.jsp">User Register</a>
                                </li>
                                <li class="nav-item">
                                    <a class="page-scroll active" href="User_Login.jsp">User Login</a>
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




        <%
            String msg = (String) session.getAttribute("msg");
            if (msg != null) {
        %>
        <script> alert("<%=msg%>");</script>
        <%
            }
            session.removeAttribute("msg");
        %>


        <style>

            .container2 {
                display: none; /* Initially hide the second form */
            }
        </style>
        <script>
            function syncEmail(val) {
                var hidden = document.getElementById('loginEmail');
                if (hidden && val) {
                    hidden.value = val.trim();
                }
            }

            function sendOTP(event) {
                event.preventDefault();
                var emailInput = document.getElementById('email');
                var email = emailInput.value.trim();
                if (!email) {
                    alert('Please enter your Email Id.');
                    return;
                }
                syncEmail(email);

                var btn = event.target.querySelector('button');
                if (btn) { btn.disabled = true; btn.textContent = 'Sending...'; }

                var xhr = new XMLHttpRequest();
                xhr.open('POST', 'SendOTP', true);
                xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
                xhr.setRequestHeader('X-Requested-With', 'XMLHttpRequest');
                xhr.onload = function () {
                    if (btn) { btn.disabled = false; btn.textContent = 'Send OTP'; }
                    if (xhr.status === 200) {
                        var statusBox = document.getElementById('otpStatusMsg');
                        try {
                            var data = JSON.parse(xhr.responseText);
                            if (statusBox) {
                                statusBox.textContent = data.message || 'OTP generated.';
                                statusBox.style.display = 'block';
                                statusBox.style.color = (data.status === 'DEMO_MODE') ? '#856404' : '#155724';
                                statusBox.style.background = (data.status === 'DEMO_MODE') ? '#fff3cd' : '#d4edda';
                                statusBox.style.border = '1px solid ' + ((data.status === 'DEMO_MODE') ? '#ffeeba' : '#c3e6cb');
                            }
                        } catch (e) {
                            if (statusBox) {
                                statusBox.textContent = 'OTP request completed. Please enter the OTP below.';
                                statusBox.style.display = 'block';
                            }
                        }
                        syncEmail(email);
                        document.querySelector('.container1').style.display = 'none';
                        document.querySelector('.container2').style.display = 'block';
                    } else {
                        alert('An error occurred while sending the OTP.');
                    }
                };
                xhr.onerror = function () {
                    if (btn) { btn.disabled = false; btn.textContent = 'Send OTP'; }
                    alert('Network error while sending OTP.');
                };
                xhr.send('email=' + encodeURIComponent(email));
            }
        </script>
        <%
            String Email = (String) session.getAttribute("email");
            String safeEmail = (Email != null && !"null".equalsIgnoreCase(Email)) ? Email : "";
        %>
 <br><br>
        <h2 class="header-title">User Login</h2>


        <div class="container1">
            <div class="formbold-main-wrapper">

                <div class="formbold-form-wrapper">

                    <form  action="SendOTP" method="post" onsubmit="sendOTP(event)">
                        <div class="formbold-mb-3">
                            <div>
                                <label for="firstname" class="formbold-form-label"> Email Id</label>
                                <input type="text" name="email" id="email" value="<%=safeEmail%>" oninput="syncEmail(this.value)" placeholder="Enter your Email Id" class="formbold-form-input" required />
                            </div>
                        </div>

                        <button class="formbold-btn" >Send OTP</button>
                    </form>
                </div>
            </div>
        </div>


        <div class="container2">

            <div class="formbold-main-wrapper">

                <div class="formbold-form-wrapper">

                    <form action="User_Login" method="post" >      
                        <div id="otpStatusMsg" style="display:none; padding:10px 14px; border-radius:6px; margin-bottom:16px; font-size:14px;"></div>

                        <input type="hidden" name="Email" id="loginEmail" value="<%=safeEmail%>" required />

                        <div class="formbold-mb-3">
                            <div>
                                <label for="firstname" class="formbold-form-label">OTP </label>
                                <input type="text" name="otp"  id="otp"  placeholder="Enter your OTP" class="formbold-form-input" required />
                            </div>

                        </div>

                        <div class="formbold-mb-3">
                            <div>
                                <label for="firstname" class="formbold-form-label">Password </label>
                                <input type="password" name="password" id="password" placeholder="Enter your Password" class="formbold-form-input" required />
                            </div>

                        </div>

                        <button class="formbold-btn" >Login Now</button>
                    </form>
                </div>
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
        <script src="assets/js/wow.min.js"></script>
        <script src="assets/js/main.js"></script>
        
        
                         
    </body>
</html>


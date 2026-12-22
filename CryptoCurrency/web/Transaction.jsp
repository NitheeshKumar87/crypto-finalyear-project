<%@page import="java.sql.ResultSet"%>
<%@page import="connection.Dbconnection"%>
<!DOCTYPE html>
<html>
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
      
        <script src="https://cdn.jsdelivr.net/npm/web3@1.10.0/dist/web3.min.js"></script>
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
                                        <a class="page-scroll active" href="Transaction.jsp">Transaction</a>
                                    </li>
                                    <li class="nav-item">
                                        <a class="page-scroll" href="Transaction_History.jsp"> History</a>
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


        
        <%
            Integer id = (Integer) session.getAttribute("id");
            String name = (String) session.getAttribute("Email");

            if (id != null && name != null) {
                try {
                    Dbconnection db = new Dbconnection();
                    ResultSet userResult = db.Select("SELECT * FROM user_registration WHERE U_Id='" + id + "' AND Email='" + name + "'");
                    if (userResult.next()) {
                        String userName = userResult.getString("User_Name");
                        String Mobile_Number = userResult.getString("Mobile_Number");

        %>


       
        <br><br>
        <h2 class="header-title">Send Transaction</h2>

<div class="formbold-main-wrapper">
    <div class="formbold-form-wrapper">
        <form id="txnForm" action="Transaction" method="POST">

            <!-- Hidden User Id -->
            <input type="hidden" name="User_Id" value="<%=id%>" readonly />

            <!-- User Name -->
            <div class="formbold-mb-3">
                <label for="username" class="formbold-form-label">User Name:</label>
                <input type="text" id="username" name="Username" 
                       value="<%=userName%>" 
                       class="formbold-form-input" readonly />
            </div>

            <!-- Email -->
            <div class="formbold-mb-3">
                <label for="email" class="formbold-form-label">Email:</label>
                <input type="email" id="email" name="Email" 
                       value="<%=name%>" 
                       class="formbold-form-input" readonly />
            </div>

            <!-- Contact -->
            <div class="formbold-mb-3">
                <label for="contact" class="formbold-form-label">Contact Number:</label>
                <input type="tel" id="contact" name="Contact" 
                       value="<%=Mobile_Number%>" 
                       class="formbold-form-input" readonly />
            </div>

            <!-- Sender -->
            <div class="formbold-mb-3">
                <label for="sender" class="formbold-form-label">Sender (from MetaMask):</label>
                <input type="text" id="sender" name="sender" 
                       class="formbold-form-input" readonly />
            </div>

            <!-- Receiver -->
            <div class="formbold-mb-3">
                <label for="accountsDropdown" class="formbold-form-label">Receiver (Ganache Accounts):</label>
                <select id="accountsDropdown" name="receiver" class="formbold-form-input" required>
                    <option value="">Loading accounts...</option>
                </select>
            </div>

            <!-- USD Amount -->
            <div class="formbold-mb-3">
                <label for="usdAmount" class="formbold-form-label">Amount in USD:</label>
                <input type="number" id="usdAmount" name="usdAmount" step="0.01" 
                       placeholder="e.g., 100.00" 
                       class="formbold-form-input" required />
            </div>

            <!-- Equivalent ETH -->
            <div class="formbold-mb-3">
                <label for="ethAmount" class="formbold-form-label">Equivalent ETH:</label>
                <input type="text" id="ethAmount" name="ethAmount" 
                       class="formbold-form-input" readonly />
            </div>

            <!-- Gas Fee -->
            <div class="formbold-mb-3">
                <label for="gasFee" class="formbold-form-label">Gas Fee (Estimated in ETH):</label>
                <input type="text" id="gasFee" name="gasFee" 
                       class="formbold-form-input" readonly />
            </div>

            <!-- Purpose -->
            <div class="formbold-mb-3">
                <label for="purpose" class="formbold-form-label">Transaction Purpose:</label>
                <textarea id="purpose" name="purpose" rows="2" 
                          class="formbold-form-input"></textarea>
            </div>

            <!-- Date & Time -->
            <div class="formbold-mb-3">
                <label for="txnDateTime" class="formbold-form-label">Transaction Date & Time:</label>
                <input type="text" id="txnDateTime" name="DateTime" 
                       class="formbold-form-input" readonly />
            </div>

            <!-- Hidden field for TxHash -->
            <input type="hidden" id="txnHash" name="TxnHash" />

            <!-- Buttons -->
            <div class="formbold-mb-3">
                <button type="button" class="formbold-btn mb-10" onclick="sendTransaction()">Send Transaction</button><br>
                <button type="reset" class="formbold-btn">Clear</button>
            </div>
        </form>
    </div>
</div>


        <!-- Status div for feedback -->
        <div id="status"></div>

        <script>
    let web3;
    const USD_PER_ETH = 4074.8558; // Example fixed rate, replace with API later

    async function init() {
        if (window.ethereum) {
            web3 = new Web3(window.ethereum);
            try {
                const accounts = await ethereum.request({ method: 'eth_requestAccounts' });
                document.getElementById("sender").value = accounts[0];
            } catch (err) {
                alert("User denied MetaMask access");
            }
        } else {
            alert("MetaMask not installed!");
        }
        

        // Load Ganache accounts
        const ganacheWeb3 = new Web3(new Web3.providers.HttpProvider("http://127.0.0.1:7545"));
        try {
            const accounts = await ganacheWeb3.eth.getAccounts();
            const dropdown = document.getElementById("accountsDropdown");
            dropdown.innerHTML = "";
            accounts.forEach(acc => {
                const option = document.createElement("option");
                option.value = acc;
                option.textContent = acc;
                dropdown.appendChild(option);
            });
        } catch (err) {
            alert("Error fetching Ganache accounts: " + err);
        }
    }

    // Auto calculate ETH and gas fee when USD is entered
    document.getElementById("usdAmount").addEventListener("input", () => {
        const usdAmount = parseFloat(document.getElementById("usdAmount").value);
        if (!isNaN(usdAmount) && usdAmount > 0) {
            const ethAmount = usdAmount / USD_PER_ETH;
            document.getElementById("ethAmount").value = ethAmount.toFixed(6);

            // Gas fee (rough estimate)
            const gasFee = 21000 * 10e-9; // ~0.00021 ETH (simplified)
            document.getElementById("gasFee").value = gasFee.toFixed(6);
        } else {
            document.getElementById("ethAmount").value = "";
            document.getElementById("gasFee").value = "";
        }
    });

   async function sendTransaction() {
    const userId = document.querySelector("input[name='User_Id']").value;
    const sender = document.getElementById("sender").value;
    
    const receiver = document.getElementById("accountsDropdown").value;
    const usdAmount = parseFloat(document.getElementById("usdAmount").value);

    if (!receiver || isNaN(usdAmount) || usdAmount <= 0) {
        alert("Receiver and valid USD amount are required");
        return;
    }
    
  

    // ? Step 1: Check backend if user is flagged
    let check = await fetch("CheckFlagServlet", {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: "User_Id=" + encodeURIComponent(userId)
    });
    let status = await check.text();

    if (status === "FLAGGED") {
        document.getElementById("status").innerHTML =
            "? User flagged as phishing. Transaction blocked.";
        return; // ? STOP ? do not call MetaMask
    }

    // ? Step 2: Only safe users reach MetaMask
    try {
       const ethAmount = (usdAmount / USD_PER_ETH).toFixed(18);

// Convert safely to Wei
const weiValue = web3.utils.toWei(ethAmount, "ether");

        const balanceWei = await web3.eth.getBalance(sender);
        const balanceEth = parseFloat(web3.utils.fromWei(balanceWei, "ether"));
        if (ethAmount > balanceEth) {
            alert("Insufficient ETH balance");
            return;
        }

        const txHash = await ethereum.request({
            method: 'eth_sendTransaction',
            params: [{
                from: sender,
                to: receiver,
                value: web3.utils.toHex(weiValue)
            }]
        });

        document.getElementById("status").innerHTML =
            "? Transaction sent! Tx Hash: " + txHash;
        document.getElementById("txnHash").value = txHash;
        document.getElementById("txnDateTime").value = getCurrentDateTime();

        // Confirmation + form submission
        let receipt = null;
        while (receipt === null) {
            receipt = await web3.eth.getTransactionReceipt(txHash);
            await new Promise(r => setTimeout(r, 2000));
        }

        // Append block number
        let blockInput = document.createElement("input");
        blockInput.type = "hidden";
        blockInput.name = "blockNumber";
        blockInput.value = receipt.blockNumber;
        document.getElementById("txnForm").appendChild(blockInput);

        document.getElementById("txnForm").submit();

 


        } catch (err) {
            console.error("Transaction Error:", err);
            document.getElementById("status").innerText = "? Error: " + err.message;
        }
    }

    function getCurrentDateTime() {
        const now = new Date();
        return now.getFullYear() + "-" +
            String(now.getMonth() + 1).padStart(2, '0') + "-" +
            String(now.getDate()).padStart(2, '0') + " " +
            String(now.getHours()).padStart(2, '0') + ":" +
            String(now.getMinutes()).padStart(2, '0') + ":" +
            String(now.getSeconds()).padStart(2, '0');
    }

    // ? Init and set current time
    window.addEventListener("load", () => {
        init();
        document.getElementById("txnDateTime").value = getCurrentDateTime();
    });
    
   

</script>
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
        <script src="assets/js/contact-form.js"></script>
        <script src="assets/js/wow.min.js"></script>
        <script src="assets/js/main.js"></script>
    </body>
</html>
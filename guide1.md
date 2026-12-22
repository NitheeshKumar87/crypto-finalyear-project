# CryptoCurrency Project — Setup & Run Guide (`guide1.md`)

This document records everything completed to get the mentor's `CryptoCurrency` Java Web project running locally, along with step-by-step instructions to start, stop, test, and troubleshoot it.

> **Note:** An original WAR backup was saved to `d:\testttttttt\CryptoCurrency\dist\CryptoCurrency.war.bak` and the mentor's SQL dump (`Correct DB\New Project 20260207 1814.sql`) was left untouched. All server runtimes live under `d:\testttttttt\runtime\`.

---

## 1. Project Overview & Stack

- **Project Path:** `d:\testttttttt\CryptoCurrency\`
- **Type:** NetBeans Java Web Application (Servlet 3.1 / JSP, Java EE 7 Web, `javax.servlet.*`)
- **Build Artifact Deployed:** `d:\testttttttt\CryptoCurrency\dist\CryptoCurrency.war`
- **Database Dump:** `d:\testttttttt\CryptoCurrency\Correct DB\New Project 20260207 1814.sql` (~45.9 MB)

### Installed Portable Runtime Stack (`d:\testttttttt\runtime\`)

| Component | Version | Location | Address / Port |
|---|---|---|---|
| **JDK** (existing) | OpenJDK `21.0.12.1` | `C:\Program Files\Microsoft\jdk-21.0.12.101-hotspot` | — |
| **Apache Tomcat** | `9.0.125` | `runtime\apache-tomcat-9.0.125\` | `http://localhost:8080/CryptoCurrency/` |
| **MariaDB** (MySQL-compatible) | `10.11.20 LTS` | `runtime\mariadb-10.11.20-winx64\` (data: `runtime\mariadb-data\`) | `127.0.0.1:3306` |
| **Ganache** (local Ethereum RPC) | `7.9.2` | `runtime\ganache\` | `http://127.0.0.1:7545` |

> **Why Tomcat 9 (not 10+)?** The project targets Java EE 7 (`javax.servlet.*`). Tomcat 10+ uses `jakarta.servlet.*` and would break the compiled servlets.

> **Why MariaDB 10.11 LTS?** It is a portable MySQL-compatible server that uses `mysql_native_password` by default, works seamlessly with the project's `mysql-connector-java-8.0.28.jar`, requires no admin installer, and imported the mentor's MySQL 5.5.34 dump cleanly.

---

## 2. Progress Completed

1. **Inspected project structure & dependencies**
   - Checked `build.xml`, `nbproject/project.properties`, `nbproject/private/private.properties`, `web/META-INF/context.xml`, all 13 Java classes in `src/java/`, JSP pages in `web/`, and SQL dump schema.
   - Identified external requirements: MySQL (`localhost:3306/blockchain_transaction`, user `root`, password `admin`), Tomcat 8/9, Ganache (`http://127.0.0.1:7545`), MetaMask (`window.ethereum`), and Gmail SMTP credentials for OTP/alerts.
   - Identified large image BLOBs in the SQL dump (user `Harish` has a ~16.8 MB JPEG), requiring `max_allowed_packet=128M`.
2. **Downloaded & configured portable runtimes**
   - Extracted Apache Tomcat `9.0.125` to `runtime\apache-tomcat-9.0.125\`.
   - Extracted MariaDB `10.11.20 LTS` to `runtime\mariadb-10.11.20-winx64\`.
   - Installed Ganache `7.9.2` locally via npm in `runtime\ganache\`.
3. **Initialized MariaDB & imported database**
   - Initialized `runtime\mariadb-data\` with `root` password `admin` and `mysql_native_password`.
   - Configured `runtime\mariadb-data\my.ini` with `bind-address=127.0.0.1`, `max_allowed_packet=128M`, `innodb_buffer_pool_size=256M`, `innodb_log_file_size=64M`, and `character-set-server=latin1`.
   - Imported `New Project 20260207 1814.sql` with **exit code 0**.
   - Verified all 5 tables and row counts:
     - `addr_blacklist`: `0` rows
     - `addr_whitelist`: `0` rows
     - `block`: `1` row
     - `transactions`: `15` rows
     - `user_registration`: `4` rows (`Harish`, `karthik`, `sathish`, `dinesh`)
4. **Deployed web app & started local blockchain**
   - Copied `dist\CryptoCurrency.war` into `runtime\apache-tomcat-9.0.125\webapps\CryptoCurrency.war`.
   - Started Ganache on `127.0.0.1:7545` with `chainId: 1337`, `networkId: 5777`, and deterministic wallet accounts.
   - Started Tomcat 9.0.125 on port `8080`.
5. **Created one-click launcher scripts**
   - `d:\testttttttt\start_project.bat`
   - `d:\testttttttt\stop_project.bat`
6. **Verified endpoints & data integrity**
   - `index.jsp`, `Admin_Log.jsp`, `User_Login.jsp`, `User_Register.jsp`, `Ganache_Account.jsp`, `IP_Block.jsp`, and `error.jsp` all return **HTTP 200**.
   - Admin login (`Admin` / `Admin`) redirects to `Admin_Home.jsp` (**HTTP 200**).
   - `User_Details.jsp` lists all 4 users (`Harish`, `karthik`, `sathish`, `dinesh`).
   - `User_Img.jsp?name=1..4` stream all 4 profile JPEGs with exact byte sizes matching the database:
     - User 1 (`Harish`): `16,775,089` bytes
     - User 2 (`karthik`): `2,841,708` bytes
     - User 3 (`sathish`): `771,596` bytes
     - User 4 (`dinesh`): `2,572,870` bytes
   - `View_Transaction.jsp` renders all **15** transactions (`PENDING`, `CONFIRMED`, `Flagged`, `Normal`).
   - `TransactionPDF` generates and downloads a valid PDF (**HTTP 200**, `3,177` bytes).
   - `Check_Transaction.jsp` correctly redirects unauthenticated visitors to `error.jsp` (Session Expired).
   - Ganache RPC (`eth_accounts` at `http://127.0.0.1:7545`) returns **10** funded accounts.

---

## 3. How to Run & Stop the Project

### Start Everything
Double-click:
```text
d:\testttttttt\start_project.bat
```
What it does:
1. Starts MariaDB on `127.0.0.1:3306` (if not already listening).
2. Starts Ganache on `127.0.0.1:7545` with Chain ID `1337` / Network ID `5777` (if not already listening).
3. Starts Apache Tomcat `9.0.125` on port `8080` (if not already listening).
4. Opens `http://localhost:8080/CryptoCurrency/` in your default browser.

### Stop Everything
Double-click:
```text
d:\testttttttt\stop_project.bat
```
What it does:
1. Runs Tomcat's `shutdown.bat`.
2. Runs `mariadb-admin.exe -u root -padmin -h 127.0.0.1 shutdown`.
3. Terminates the process listening on port `7545` (Ganache).

---

## 4. URLs & Credentials

### Key URLs
| Page | URL |
|---|---|
| Home Page | `http://localhost:8080/CryptoCurrency/` |
| Admin Login | `http://localhost:8080/CryptoCurrency/Admin_Log.jsp` |
| Admin Home | `http://localhost:8080/CryptoCurrency/Admin_Home.jsp` |
| User Approval | `http://localhost:8080/CryptoCurrency/User_Approval.jsp` |
| User Details | `http://localhost:8080/CryptoCurrency/User_Details.jsp` |
| View Transactions | `http://localhost:8080/CryptoCurrency/View_Transaction.jsp` |
| PDF Export | `http://localhost:8080/CryptoCurrency/TransactionPDF` |
| User Login | `http://localhost:8080/CryptoCurrency/User_Login.jsp` |
| User Register | `http://localhost:8080/CryptoCurrency/User_Register.jsp` |
| Ganache Accounts | `http://localhost:8080/CryptoCurrency/Ganache_Account.jsp` |

### Admin Login
- **Username:** `Admin`
- **Password:** `Admin`

### Database Credentials
- **Host / Port:** `127.0.0.1:3306` (also `localhost:3306`)
- **Database:** `blockchain_transaction`
- **Username:** `root`
- **Password:** `admin`

### Existing Users in `user_registration`
*(Personal details masked for repository safety — check your local database dump for actual test accounts.)*
| `U_Id` | Name | Email | Password | Status | Flagged |
|---|---|---|---|---|---|
| 1 | `<USER_1>` | `<USER_1_EMAIL>` | `<USER_1_PASSWORD>` | `Approved` | `0` |
| 2 | `<USER_2>` | `<USER_2_EMAIL>` | `<USER_2_PASSWORD>` | `NO` (pending) | `0` |
| 3 | `<USER_3>` | `<USER_3_EMAIL>` | `<USER_3_PASSWORD>` | `Approved` | `0` |
| 4 | `<USER_4>` | `<USER_4_EMAIL>` | `<USER_4_PASSWORD>` | `Approved` | `0` |

### Ganache & MetaMask Settings
If you want to send live test transactions from `Transaction.jsp` or connect from `User_Home.jsp`, add this custom network in **MetaMask**:
- **Network Name:** Ganache Local
- **RPC URL:** `http://127.0.0.1:7545`
- **Chain ID:** `1337`
- **Currency Symbol:** `ETH`
- **Deterministic Mnemonic (for importing test accounts):**
  ```text
  myth like bonus scare over problem client lizard pioneer submit female collect
  ```

---

## 5. How to Test Quickly

1. Open `http://localhost:8080/CryptoCurrency/Admin_Log.jsp` and sign in with `Admin` / `Admin`.
2. Visit **User Approval** (`karthik` is pending approval), **User Details** (verify all 4 photos load), and **View Transactions** (verify 15 rows display).
3. Click / open `http://localhost:8080/CryptoCurrency/TransactionPDF` to verify PDF report generation.
4. Open `http://localhost:8080/CryptoCurrency/Ganache_Account.jsp` to confirm all 10 Ganache test accounts load from `127.0.0.1:7545`.
5. *(Optional)* Skip **Send Alerts to All Users** unless you have updated the SMTP credentials in `Send_Mail.java`.

---

## 6. Known Limitations / Mentor Code Quirks

- **User Login (`User_Login.jsp`) & OTP (`SendOTP.java`):**
  - `SendOTP.java`, `Send_Mail.java`, `User_Register.jsp`, and `web/js/location.js` had hardcoded credentials/API keys replaced with placeholders (`YOUR_EMAIL@gmail.com`, `YOUR_GMAIL_APP_PASSWORD`, `YOUR_GOOGLE_MAPS_API_KEY`, `YOUR_TOMTOM_API_KEY`) before uploading to GitHub. Replace them with your own credentials locally if you need email OTP/alerts or map geocoding.
  - `User_Login.jsp` line 191 sets `<input type="hidden" name="Email" value="<%=Email%>" />` on initial render before the AJAX **Send OTP** call runs, so the hidden `Email` value can stay `"null"` on the first login attempt unless the page is updated.
  - `User_Login.java` line 46 has a stray semicolon (`if (Integer.parseInt(enteredOtp) == sessionOtp) ;`), so it only checks that an OTP exists in the session and parses as an integer.
- **Harmless 404 on Landing Page:** `index.jsp` references `assets/js/contact-form.js`, which is missing from the uploaded project folder; it does not affect core functionality.
- **User Image URL Parameter:** `User_Img.jsp` expects `?name=<U_Id>` (for example `User_Img.jsp?name=3`), not `?U_Id=`.
- **Browser Automation Check:** Automated Chrome inspection could not run because Chrome remote debugging (`DevToolsActivePort`) was not enabled; all pages, images, PDFs, database rows, and RPC calls were verified directly via HTTP/SQL/RPC checks.
- **If You Modify Java Files:** Tomcat is currently running the pre-built `dist\CryptoCurrency.war`. Any edits to `.java` files require recompiling and redeploying the WAR into `runtime\apache-tomcat-9.0.125\webapps\`.
## 7. `cryptofix_01` Changelog & Fixes Applied

Before applying fixes, `dist\CryptoCurrency.war` was backed up to `dist\CryptoCurrency.war.bak`. The mentor's original `.sql` dump was not modified.

### Bugs Fixed
1. **OTP Verification Bypass (`User_Login.java`):** Removed the stray semicolon after the OTP check; added null, blank, and `NumberFormatException` validation so malformed or wrong OTPs are rejected cleanly instead of authenticating or throwing HTTP 500.
2. **Hidden Email Bug (`User_Login.jsp`):** Synced the email input into the hidden login form `Email` field both on input and after the AJAX **Send OTP** call (never submitting `"null"`). Also fixed trailing spaces in `type="password"` and added a clear status banner for `SENT` vs `DEMO_MODE`.
3. **Externalized SMTP & Local-Demo Fallback (`SmtpConfig.java`, `SendOTP.java`, `Send_Mail.java`):** Replaced hardcoded Gmail credentials with `SmtpConfig` (reads `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD` env vars or `WEB-INF/smtp.properties`). When unconfigured or when delivery fails, `SendOTP` logs `[LOCAL-DEMO OTP] Email=... OTP=...` to Tomcat stdout and returns JSON `{"status":"DEMO_MODE",...}` so testing and live demos are never blocked. `Send_Mail` skips cleanly with a clear session message when unconfigured.
4. **IP Blocking Fixes (`User_Login.java`, `IPBlockFilter.java`):**
   - `User_Login.java` now blocks `request.getRemoteAddr()` (matching `IPBlockFilter`) instead of `InetAddress.getLocalHost()`, redirects to `IP_Block.jsp` instead of missing `block.jsp`, and avoids duplicate `block` rows.
   - `IPBlockFilter.java` now exempts `/IP_Block.jsp`, `/assets/`, and `/favicon.ico` to prevent infinite redirect loops once an IP is blocked, and safely closes JDBC resources.
5. **Removed Dead 404 Script (`assets/js/contact-form.js`):** Removed the missing `<script src="assets/js/contact-form.js">` reference from all **14** JSPs (including `index.jsp`).
6. **User Image Endpoint (`User_Img.jsp`):** Now supports both `?name=<U_Id>` and `?U_Id=<U_Id>`, returns HTTP `400`/`404` for missing/invalid IDs instead of HTTP `500`, and closes JDBC connections properly.
7. **Blacklist / Whitelist & Risk Check (`Check_Transaction.jsp`, `RiskEngine.java`):** Added case-insensitive lookups against `addr_blacklist`, `addr_whitelist`, and both `Sender_Address` and `Receiver_Address` in `transactions`, plus division-by-zero protection in `RiskEngine.java`. Seeded two safe Ganache test entries in the live MariaDB database only (`0xFFcf...` blacklisted, `0x22d4...` whitelisted).
8. **Transaction Graph & Anomaly Visualization (`TransactionGraphServlet.java`, `Transaction_Graph.jsp`):** Implemented `/api/graph-data` (JSON) and `Transaction_Graph.jsp` (interactive offline HTML5 Canvas graph showing sender-receiver flows, flagged/blacklisted/whitelisted highlights, summary stats, hover/click details, and a flagged-only filter). Fixed broken navbar link `Transaction_List1.jsp` → `Transaction_List.jsp` in `View_Transaction.jsp` and added `Graph` nav links across admin/user pages.
9. **Blocked Transaction Page (`transaction_blocked.jsp`):** Added the missing page referenced by `Transaction.java` so blocked high-risk/blacklisted transactions render cleanly instead of returning HTTP 404.
10. **Standard Servlet 3.1 Multipart Upload (`User_Register.java`, `Update_UserProfile.java`, `User_Profile.jsp`):** Migrated `User_Register.java` from the removed Tomcat-internal `ServletFileUpload` class to standard `@MultipartConfig` + `request.getPart(...)`, and added optional profile image upload + current photo preview to `User_Profile.jsp` / `Update_UserProfile.java`.

### Configuring `smtp.properties` (Optional)
Copy `CryptoCurrency\web\WEB-INF\smtp.properties.example` to `CryptoCurrency\web\WEB-INF\smtp.properties` (gitignored!) and fill in your credentials, **or** set environment variables before starting Tomcat:
```text
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=YOUR_EMAIL@gmail.com
SMTP_PASSWORD=YOUR_GMAIL_APP_PASSWORD
```
If left unconfigured, **local demo mode** stays active and generated OTPs appear in Tomcat stdout/logs as:
```text
[LOCAL-DEMO OTP] Email=<email> OTP=<6-digit-code> (...)
```

### Exact Rebuild & Redeploy Command
```powershell
$proj = "D:\testttttttt\CryptoCurrency"
$tomcatLib = "D:\testttttttt\runtime\apache-tomcat-9.0.125\lib"
$staging = "D:\testttttttt\runtime\war_staging"
$jdkBin = "C:\Program Files\Microsoft\jdk-21.0.12.101-hotspot\bin"

if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }
New-Item -ItemType Directory -Force -Path "$staging\WEB-INF\classes", "$staging\WEB-INF\lib" | Out-Null
Copy-Item "$proj\web\*" $staging -Recurse -Force
Copy-Item "$proj\lib\*.jar" "$staging\WEB-INF\lib\" -Force
Copy-Item "$proj\src\conf\MANIFEST.MF" "$staging\META-INF\MANIFEST.MF" -Force

$cp = ((Get-ChildItem "$proj\lib\*.jar").FullName + (Get-ChildItem "$tomcatLib\*.jar").FullName) -join ";"
$javaFiles = (Get-ChildItem "$proj\src\java" -Recurse -Filter "*.java").FullName
& "$jdkBin\javac.exe" --release 8 -Xlint:-options -encoding UTF-8 -cp $cp -d "$staging\WEB-INF\classes" $javaFiles

Push-Location $staging; & "$jdkBin\jar.exe" -cf "$proj\dist\CryptoCurrency.war" .; Pop-Location
Remove-Item "D:\testttttttt\runtime\apache-tomcat-9.0.125\webapps\CryptoCurrency" -Recurse -Force -ErrorAction SilentlyContinue
Copy-Item "$proj\dist\CryptoCurrency.war" "D:\testttttttt\runtime\apache-tomcat-9.0.125\webapps\CryptoCurrency.war" -Force
Remove-Item $staging -Recurse -Force
```

### E2E Verification Results (`cryptofix_01`)
- All **15** Java sources compiled cleanly under `--release 8` (JDK 21, `javax.servlet.*`).
- Registration (multipart), pending-user block, Admin approval, `SendOTP` local-demo fallback, malformed/wrong OTP rejection, valid OTP login → `User_Home.jsp` all passed.
- `Check_Transaction.jsp` verified `BLACKLISTED`, `WHITELISTED`, and history lookups; blacklisted `/Transaction` POST redirected to `transaction_blocked.jsp` (HTTP 200).
- `Transaction_Graph.jsp` (HTTP 200) and `/api/graph-data` returned `14` nodes, `15` edges (`7` flagged, `1` blacklisted, `1` whitelisted).
- `UpdateUserProfile` updated profile name and image without losing session.
- `View_Transaction.jsp` (`Transaction_List1.jsp` fixed), `Transaction_List.jsp`, `TransactionPDF` (3,718 B), and `Send_Mail` unconfigured fallback all returned HTTP 200.
- 4 failed logins triggered `IP_Block.jsp` and blocked subsequent `index.jsp` requests with zero redirect loops (test IP row cleaned up afterward).
- `User_Img.jsp` passed `?name=3` (200), `?U_Id=3` (200), and missing param (400).
- Zero `contact-form.js` references remain across all JSPs.
- **Database Backup Note:** To reset the database back to the original mentor dump later, re-import `d:\testttttttt\CryptoCurrency\Correct DB\New Project 20260207 1814.sql` with `--max_allowed_packet=128M`:
  ```bat
  "d:\testttttttt\runtime\mariadb-10.11.20-winx64\bin\mariadb.exe" -u root -padmin -h 127.0.0.1 --max_allowed_packet=128M < "d:\testttttttt\CryptoCurrency\Correct DB\New Project 20260207 1814.sql"
  ```


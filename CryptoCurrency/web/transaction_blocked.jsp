<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Transaction Blocked</title>
    <link rel="stylesheet" href="assets/css/bootstrap-5.0.0-alpha-1.min.css">
    <style>
        body { background: #fdecea; display: flex; align-items: center; justify-content: center; min-height: 100vh; font-family: sans-serif; }
        .card-box { background: #fff; padding: 36px; border-radius: 14px; box-shadow: 0 8px 24px rgba(0,0,0,0.1); max-width: 480px; text-align: center; border-top: 6px solid #c62828; }
        h2 { color: #c62828; margin-bottom: 12px; }
    </style>
</head>
<body>
    <div class="card-box">
        <h2>Transaction Blocked</h2>
        <p><%= session.getAttribute("msg") != null ? session.getAttribute("msg") : "This transaction was flagged as risky or involves a blacklisted address." %></p>
        <% session.removeAttribute("msg"); %>
        <a href="Transaction.jsp" class="btn btn-primary">Back to Transactions</a>
        <a href="Transaction_Graph.jsp" class="btn btn-outline-danger ml-2">View Risk Graph</a>
    </div>
</body>
</html>

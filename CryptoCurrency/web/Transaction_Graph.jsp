<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    boolean isUser = (session.getAttribute("id") != null);
    boolean isAdmin = (session.getAttribute("userName") != null);
    if (!isUser && !isAdmin) {
        session.setAttribute("msg", "Session Out Please Login");
        response.sendRedirect("error.jsp");
        return;
    }
    String homeLink = isAdmin ? "Admin_Home.jsp" : "User_Home.jsp";
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Transaction Graph - CryptoCurrency</title>
    <link rel="stylesheet" href="assets/css/bootstrap-5.0.0-alpha-1.min.css">
    <link rel="stylesheet" href="assets/css/LineIcons.2.0.css">
    <link rel="stylesheet" href="assets/css/animate.css">
    <link rel="stylesheet" href="assets/css/main.css">
    <style>
        .graph-section { padding: 30px 20px 60px; background: #f4f6f9; }
        .stats-bar { display: flex; flex-wrap: wrap; gap: 14px; justify-content: center; margin-bottom: 18px; }
        .stat-pill { background: #fff; border-radius: 10px; padding: 10px 18px; box-shadow: 0 2px 8px rgba(0,0,0,0.08); font-size: 14px; }
        .stat-pill b { font-size: 18px; margin-right: 6px; }
        .controls-bar { display: flex; flex-wrap: wrap; gap: 12px; justify-content: center; align-items: center; margin-bottom: 14px; }
        .legend-dot { display: inline-block; width: 12px; height: 12px; border-radius: 50%; margin-right: 5px; vertical-align: middle; }
        #graphWrap { position: relative; max-width: 1120px; margin: 0 auto; background: #fff; border-radius: 14px; box-shadow: 0 6px 20px rgba(0,0,0,0.1); overflow: hidden; }
        #graphCanvas { display: block; width: 100%; height: 560px; cursor: grab; }
        #tooltip { position: absolute; display: none; max-width: 340px; background: #1e293b; color: #f8fafc; padding: 10px 14px; border-radius: 8px; font-size: 12px; line-height: 1.5; pointer-events: none; box-shadow: 0 8px 20px rgba(0,0,0,0.25); z-index: 20; word-break: break-all; }
        #detailsPanel { max-width: 1120px; margin: 16px auto 0; background: #fff; border-radius: 10px; padding: 16px 20px; box-shadow: 0 2px 10px rgba(0,0,0,0.07); font-size: 14px; }
    </style>
</head>
<body>
    <header class="header navbar-area">
        <div class="container" style="max-width:100%;">
            <nav class="navbar navbar-expand-lg">
                <a class="navbar-brand" href="<%=homeLink%>"><h2 style="color:#fff;">CryptoCurrency</h2></a>
                <div class="collapse navbar-collapse sub-menu-bar" id="navbarSupportedContent">
                    <ul id="nav" class="navbar-nav ml-auto">
                        <li class="nav-item"><a class="page-scroll" href="<%=homeLink%>">Home</a></li>
                        <% if (isAdmin) { %>
                        <li class="nav-item"><a class="page-scroll" href="User_Approval.jsp">User Approval</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Transaction_List.jsp">Transaction List</a></li>
                        <li class="nav-item"><a class="page-scroll" href="View_Transaction.jsp">Flagged Txns</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Admin_Manage.jsp">Manage</a></li>
                        <% } else { %>
                        <li class="nav-item"><a class="page-scroll" href="Transaction.jsp">Transaction</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Transaction_History.jsp">History</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Check_Transaction.jsp">Check Address</a></li>
                        <% } %>
                        <li class="nav-item"><a class="page-scroll active" href="Transaction_Graph.jsp">Graph</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Blockchain_Explorer.jsp">Blockchain</a></li>
                        <li class="nav-item"><a class="page-scroll" href="index.jsp">Log Out</a></li>
                    </ul>
                </div>
            </nav>
        </div>
    </header>

    <section class="hero-section" style="padding: 120px 0 40px;">
        <div class="container">
            <h1 class="text-white" style="text-align:center;">Transaction Flow &amp; Anomaly Graph</h1>
            <p class="text-white" style="text-align:center; opacity:0.9;">
                Visualizing sender-to-receiver Ethereum flows with flagged, blacklisted, and whitelisted addresses highlighted.
            </p>
        </div>
    </section>

    <section class="graph-section">
        <div class="stats-bar">
            <div class="stat-pill"><b id="statNodes">0</b> Addresses</div>
            <div class="stat-pill"><b id="statEdges">0</b> Transactions</div>
            <div class="stat-pill" style="color:#c62828;"><b id="statFlagged">0</b> Flagged</div>
            <div class="stat-pill" style="color:#7f1d1d;"><b id="statBlack">0</b> Blacklisted</div>
            <div class="stat-pill" style="color:#2e7d32;"><b id="statWhite">0</b> Whitelisted</div>
        </div>

        <div class="controls-bar">
            <span><span class="legend-dot" style="background:#0563db;"></span>Normal</span>
            <span><span class="legend-dot" style="background:#dc2626;"></span>Flagged / High-Risk</span>
            <span><span class="legend-dot" style="background:#450a0a; border:2px solid #ef4444;"></span>Blacklisted</span>
            <span><span class="legend-dot" style="background:#16a34a;"></span>Whitelisted</span>
            <label style="margin-left:14px; cursor:pointer;">
                <input type="checkbox" id="flaggedOnly"> Show Flagged / Blacklisted Only
            </label>
            <button type="button" id="reloadBtn" class="btn btn-sm btn-primary">Refresh Graph</button>
        </div>

        <div id="graphWrap">
            <canvas id="graphCanvas" width="1120" height="560"></canvas>
            <div id="tooltip"></div>
        </div>

        <div id="detailsPanel">
            Hover over or click any address node to inspect transaction volume, risk score, and anomaly reasons.
        </div>
    </section>

    <script>
    (function () {
        const canvas = document.getElementById('graphCanvas');
        const ctx = canvas.getContext('2d');
        const tooltip = document.getElementById('tooltip');
        const details = document.getElementById('detailsPanel');
        const flaggedOnlyChk = document.getElementById('flaggedOnly');
        let rawData = { nodes: [], edges: [] };
        let positionedNodes = [];
        let visibleEdges = [];
        let selectedId = null;

        function shortAddr(a) {
            if (!a || a.length <= 14) return a || '';
            return a.slice(0, 6) + '...' + a.slice(-4);
        }

        function nodeColor(n) {
            if (n.blacklisted) return '#450a0a';
            if (n.flagged || n.maxRisk >= 70) return '#dc2626';
            if (n.whitelisted) return '#16a34a';
            if (n.maxRisk >= 50) return '#f59e0b';
            return '#0563db';
        }

        function layoutAndDraw() {
            const onlyFlagged = flaggedOnlyChk.checked;
            const filteredNodes = rawData.nodes.filter(n => !onlyFlagged || n.flagged || n.blacklisted);
            const nodeSet = new Set(filteredNodes.map(n => n.id));
            visibleEdges = rawData.edges.filter(e =>
                nodeSet.has(e.source) && nodeSet.has(e.target) && (!onlyFlagged || e.flagged)
            );

            const W = canvas.width;
            const H = canvas.height;
            const cx = W / 2;
            const cy = H / 2;
            const rx = Math.min(W * 0.39, 410);
            const ry = Math.min(H * 0.37, 200);

            positionedNodes = filteredNodes.map((n, i) => {
                const angle = (2 * Math.PI * i) / Math.max(filteredNodes.length, 1) - Math.PI / 2;
                return Object.assign({}, n, {
                    x: cx + rx * Math.cos(angle),
                    y: cy + ry * Math.sin(angle),
                    r: Math.min(30, 14 + Math.sqrt(n.txCount || 0) * 4)
                });
            });

            draw();
        }

        function draw() {
            const W = canvas.width, H = canvas.height;
            ctx.clearRect(0, 0, W, H);
            ctx.fillStyle = '#fafcff';
            ctx.fillRect(0, 0, W, H);

            if (positionedNodes.length === 0) {
                ctx.fillStyle = '#64748b';
                ctx.font = '16px sans-serif';
                ctx.textAlign = 'center';
                ctx.fillText('No matching addresses to display.', W / 2, H / 2);
                return;
            }

            const byId = {};
            positionedNodes.forEach(n => { byId[n.id] = n; });

            // Draw directed edges
            visibleEdges.forEach(e => {
                const s = byId[e.source];
                const t = byId[e.target];
                if (!s || !t) return;

                ctx.save();
                ctx.strokeStyle = e.flagged ? '#dc2626' : '#94a3b8';
                ctx.lineWidth = e.flagged ? 2.4 : 1.4;
                ctx.globalAlpha = e.flagged ? 0.9 : 0.65;

                if (s.id === t.id) {
                    // Self-loop
                    ctx.beginPath();
                    ctx.arc(s.x, s.y - s.r - 12, 14, 0, Math.PI * 2);
                    ctx.stroke();
                } else {
                    const dx = t.x - s.x, dy = t.y - s.y;
                    const dist = Math.hypot(dx, dy) || 1;
                    const ux = dx / dist, uy = dy / dist;
                    const x1 = s.x + ux * s.r, y1 = s.y + uy * s.r;
                    const x2 = t.x - ux * (t.r + 6), y2 = t.y - uy * (t.r + 6);

                    ctx.beginPath();
                    ctx.moveTo(x1, y1);
                    ctx.lineTo(x2, y2);
                    ctx.stroke();

                    // Arrowhead
                    const angle = Math.atan2(dy, dx);
                    ctx.fillStyle = ctx.strokeStyle;
                    ctx.beginPath();
                    ctx.moveTo(x2 + ux * 5, y2 + uy * 5);
                    ctx.lineTo(x2 - 7 * Math.cos(angle - 0.45), y2 - 7 * Math.sin(angle - 0.45));
                    ctx.lineTo(x2 - 7 * Math.cos(angle + 0.45), y2 - 7 * Math.sin(angle + 0.45));
                    ctx.closePath();
                    ctx.fill();
                }
                ctx.restore();
            });

            // Draw nodes
            positionedNodes.forEach(n => {
                ctx.save();
                if (n.id === selectedId) {
                    ctx.beginPath();
                    ctx.arc(n.x, n.y, n.r + 6, 0, Math.PI * 2);
                    ctx.strokeStyle = '#0ea5e9';
                    ctx.lineWidth = 3;
                    ctx.stroke();
                }
                ctx.beginPath();
                ctx.arc(n.x, n.y, n.r, 0, Math.PI * 2);
                ctx.fillStyle = nodeColor(n);
                ctx.fill();
                ctx.lineWidth = n.blacklisted ? 3 : 2;
                ctx.strokeStyle = n.blacklisted ? '#ef4444' : '#ffffff';
                ctx.stroke();

                ctx.fillStyle = '#0f172a';
                ctx.font = '11px monospace';
                ctx.textAlign = 'center';
                ctx.fillText(shortAddr(n.label), n.x, n.y + n.r + 14);

                ctx.fillStyle = '#ffffff';
                ctx.font = 'bold 11px sans-serif';
                ctx.fillText(n.maxRisk > 0 ? String(n.maxRisk) : String(n.txCount), n.x, n.y + 4);
                ctx.restore();
            });
        }

        function findNodeAt(mx, my) {
            const rect = canvas.getBoundingClientRect();
            const x = (mx - rect.left) * (canvas.width / rect.width);
            const y = (my - rect.top) * (canvas.height / rect.height);
            for (let i = positionedNodes.length - 1; i >= 0; i--) {
                const n = positionedNodes[i];
                if (Math.hypot(x - n.x, y - n.y) <= n.r + 4) return n;
            }
            return null;
        }

        function describeNode(n) {
            const tags = [];
            if (n.blacklisted) tags.push('BLACKLISTED');
            if (n.whitelisted) tags.push('WHITELISTED');
            if (n.flagged) tags.push('FLAGGED');
            if (tags.length === 0) tags.push('NORMAL');
            return '<b>' + n.label + '</b> [' + tags.join(', ') + ']<br>'
                 + 'Transactions: ' + n.txCount + ' | Max Risk: ' + n.maxRisk + '<br>'
                 + 'Sent: ' + n.sentEth + ' ETH | Received: ' + n.receivedEth + ' ETH'
                 + (n.note ? '<br>Note: ' + n.note : '')
                 + (n.reasons ? '<br>Reasons: ' + n.reasons : '');
        }

        canvas.addEventListener('mousemove', function (ev) {
            const n = findNodeAt(ev.clientX, ev.clientY);
            if (n) {
                canvas.style.cursor = 'pointer';
                tooltip.innerHTML = describeNode(n);
                tooltip.style.display = 'block';
                const rect = document.getElementById('graphWrap').getBoundingClientRect();
                tooltip.style.left = Math.min(ev.clientX - rect.left + 14, rect.width - 350) + 'px';
                tooltip.style.top = Math.max(ev.clientY - rect.top - 10, 8) + 'px';
            } else {
                canvas.style.cursor = 'default';
                tooltip.style.display = 'none';
            }
        });

        canvas.addEventListener('mouseleave', function () {
            tooltip.style.display = 'none';
        });

        canvas.addEventListener('click', function (ev) {
            const n = findNodeAt(ev.clientX, ev.clientY);
            if (n) {
                selectedId = n.id;
                details.innerHTML = describeNode(n);
                draw();
            }
        });

        function loadGraph() {
            fetch('api/graph-data')
                .then(r => r.json())
                .then(data => {
                    if (data.error) {
                        details.innerHTML = '<span style="color:#c62828;">Error loading graph: ' + data.error + '</span>';
                        return;
                    }
                    rawData = data;
                    document.getElementById('statNodes').textContent = data.nodes.length;
                    document.getElementById('statEdges').textContent = data.edges.length;
                    document.getElementById('statFlagged').textContent = data.nodes.filter(n => n.flagged).length;
                    document.getElementById('statBlack').textContent = data.nodes.filter(n => n.blacklisted).length;
                    document.getElementById('statWhite').textContent = data.nodes.filter(n => n.whitelisted).length;
                    layoutAndDraw();
                })
                .catch(err => {
                    details.innerHTML = '<span style="color:#c62828;">Failed to fetch graph data: ' + err + '</span>';
                });
        }

        flaggedOnlyChk.addEventListener('change', layoutAndDraw);
        document.getElementById('reloadBtn').addEventListener('click', loadGraph);
        loadGraph();
    })();
    </script>
    <script src="assets/js/bootstrap.bundle-5.0.0.alpha-1-min.js"></script>
    <script src="assets/js/wow.min.js"></script>
    <script src="assets/js/main.js"></script>
</body>
</html>

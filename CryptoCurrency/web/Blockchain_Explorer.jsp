<%@page import="java.util.UUID"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    boolean isUser = (session.getAttribute("id") != null);
    boolean isAdmin = (session.getAttribute("userName") != null);
    if (!isUser && !isAdmin) {
        session.setAttribute("msg", "Please log in to view the Blockchain Explorer.");
        response.sendRedirect("Admin_Log.jsp");
        return;
    }
    String homeLink = isAdmin ? "Admin_Home.jsp" : "User_Home.jsp";
    String csrfToken = (String) session.getAttribute("adminCsrfToken");
    if (isAdmin && (csrfToken == null || csrfToken.isEmpty())) {
        csrfToken = UUID.randomUUID().toString();
        session.setAttribute("adminCsrfToken", csrfToken);
    }
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Blockchain Explorer - CryptoCurrency</title>
    <link rel="stylesheet" href="assets/css/bootstrap-5.0.0-alpha-1.min.css">
    <link rel="stylesheet" href="assets/css/LineIcons.2.0.css">
    <link rel="stylesheet" href="assets/css/animate.css">
    <link rel="stylesheet" href="assets/css/main.css">
    <style>
        .nav-item a { font-size: 15px !important; }
        .exp-section { padding: 36px 20px 70px; background: #f4f6f9; }
        .kpi-grid { display: flex; flex-wrap: wrap; gap: 16px; justify-content: center; margin-bottom: 26px; }
        .kpi-card {
            background: #fff; border-radius: 12px; padding: 16px 24px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.07); text-align: center; min-width: 170px;
        }
        .kpi-num { font-size: 24px; font-weight: 700; line-height: 1.2; color: #0f172a; }
        .kpi-label { font-size: 13px; color: #64748b; margin-top: 4px; }
        .panel-card {
            background: #fff; border-radius: 14px; padding: 24px;
            box-shadow: 0 4px 16px rgba(0,0,0,0.07); margin-bottom: 26px;
        }
        .panel-header { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; margin-bottom: 16px; }
        .panel-header h3 { font-size: 20px; margin: 0; color: #1e293b; }
        .mono { font-family: Consolas, monospace; font-size: 12.5px; word-break: break-all; }
        .badge-pill { display: inline-block; padding: 3px 10px; border-radius: 999px; font-size: 12px; font-weight: 700; }
        .badge-online { background: #dcfce7; color: #166534; }
        .badge-offline { background: #fee2e2; color: #991b1b; }
        .badge-normal { background: #e0f2fe; color: #075985; }
        .badge-white { background: #dcfce7; color: #166534; }
        .badge-black { background: #fee2e2; color: #991b1b; }
        table.exp-table { width: 100%; border-collapse: collapse; font-size: 13.5px; }
        table.exp-table th, table.exp-table td { padding: 10px 12px; border-bottom: 1px solid #e2e8f0; vertical-align: middle; }
        table.exp-table th { background: #0563db; color: #fff; font-weight: 600; }
        table.exp-table tr:nth-child(even) td { background: #f8fafc; }
        .demo-form { display: flex; flex-wrap: wrap; gap: 10px; align-items: end; }
        .demo-field { display: flex; flex-direction: column; gap: 4px; flex: 1; min-width: 200px; }
        .demo-field label { font-size: 13px; font-weight: 600; color: #334155; }
        .demo-field select, .demo-field input {
            padding: 8px 10px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; background: #fff;
        }
        .btn-exp {
            background: #0563db; color: #fff; padding: 9px 18px; border-radius: 8px;
            border: none; font-size: 14px; font-weight: 600; cursor: pointer;
        }
        .btn-exp:hover { background: #044fae; }
        .btn-exp:disabled { opacity: 0.6; cursor: not-allowed; }
        .tx-result { margin-top: 14px; padding: 12px 16px; border-radius: 10px; font-size: 13.5px; display: none; }
        .tx-ok { background: #e8f5e9; color: #1b5e20; border-left: 5px solid #2e7d32; }
        .tx-err { background: #fdecea; color: #b71c1c; border-left: 5px solid #c62828; }
        .block-box { border: 1px solid #e2e8f0; border-radius: 10px; padding: 14px 16px; margin-bottom: 14px; background: #fafcff; }
        .block-head { display: flex; flex-wrap: wrap; justify-content: space-between; gap: 8px; margin-bottom: 8px; }
        .tx-item { padding: 8px 10px; background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; margin-top: 6px; font-size: 12.5px; }
        .tx-flagged { border-left: 4px solid #dc2626; background: #fef2f2; }
        /* Visual Blockchain Chain */
        .chain-scroll { display: flex; align-items: center; gap: 0; overflow-x: auto; padding: 14px 6px 18px; }
        .chain-block {
            min-width: 178px; background: linear-gradient(145deg, #0f172a, #1e3a8a); color: #fff;
            border-radius: 12px; padding: 12px 14px; flex-shrink: 0; cursor: pointer;
            box-shadow: 0 6px 16px rgba(15,23,42,0.22); border: 2px solid transparent;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .chain-block:hover { transform: translateY(-4px); box-shadow: 0 10px 22px rgba(15,23,42,0.3); }
        .chain-block.blk-genesis { background: linear-gradient(145deg, #1e293b, #334155); }
        .chain-block.blk-flagged { background: linear-gradient(145deg, #450a0a, #b91c1c); border-color: #fca5a5; }
        .chain-block.blk-active { border-color: #38bdf8; box-shadow: 0 0 0 3px rgba(56,189,248,0.35); }
        .cb-title { font-size: 15px; font-weight: 700; display: flex; justify-content: space-between; align-items: center; }
        .cb-hash { font-family: Consolas, monospace; font-size: 11px; opacity: 0.85; margin: 6px 0; }
        .cb-meta { font-size: 11.5px; opacity: 0.9; display: flex; justify-content: space-between; }
        .cb-gas-bar { height: 5px; background: rgba(255,255,255,0.2); border-radius: 99px; margin-top: 8px; overflow: hidden; }
        .cb-gas-fill { height: 100%; background: #38bdf8; border-radius: 99px; }
        .chain-block.blk-flagged .cb-gas-fill { background: #fca5a5; }
        .chain-link { display: flex; flex-direction: column; align-items: center; padding: 0 6px; flex-shrink: 0; color: #64748b; }
        .chain-link span { font-size: 10px; font-family: Consolas, monospace; margin-top: 2px; }
        /* Visual Balance Chart */
        .bal-row { display: flex; align-items: center; gap: 10px; margin-bottom: 10px; font-size: 12.5px; }
        .bal-label { width: 150px; flex-shrink: 0; font-family: Consolas, monospace; color: #334155; }
        .bal-track { flex: 1; height: 22px; background: #e2e8f0; border-radius: 6px; overflow: hidden; position: relative; }
        .bal-fill { height: 100%; border-radius: 6px; transition: width 0.5s ease; display: flex; align-items: center; justify-content: flex-end; padding-right: 8px; color: #fff; font-weight: 700; font-size: 11.5px; min-width: 72px; }
        .bal-normal { background: linear-gradient(90deg, #0563db, #38bdf8); }
        .bal-white { background: linear-gradient(90deg, #15803d, #4ade80); }
        .bal-black { background: linear-gradient(90deg, #b91c1c, #f87171); }
        .bal-tag { width: 92px; flex-shrink: 0; text-align: center; }
        /* Visual TX Flow Pill */
        .tx-flow { display: flex; align-items: center; flex-wrap: wrap; gap: 8px; margin-top: 6px; }
        .tx-node { background: #f1f5f9; border: 1px solid #cbd5e1; border-radius: 8px; padding: 4px 10px; font-family: Consolas, monospace; font-size: 12px; color: #0f172a; }
        .tx-node.node-black { background: #fee2e2; border-color: #ef4444; color: #991b1b; font-weight: 700; }
        .tx-node.node-white { background: #dcfce7; border-color: #22c55e; color: #166534; font-weight: 700; }
        .tx-arrow { display: inline-flex; flex-direction: column; align-items: center; color: #0563db; font-weight: 700; font-size: 11.5px; }
        .tx-arrow.arrow-flag { color: #dc2626; }
        .block-highlight { border-color: #0563db !important; box-shadow: 0 0 0 3px rgba(5,99,219,0.2); }
        @keyframes blockPopIn {
            0% { opacity: 0; transform: scale(0.6) translateX(30px); box-shadow: 0 0 0 0 rgba(34,197,94,0.75); }
            60% { opacity: 1; transform: scale(1.06) translateX(0); box-shadow: 0 0 0 10px rgba(34,197,94,0.35); }
            100% { opacity: 1; transform: scale(1) translateX(0); box-shadow: 0 0 0 3px rgba(34,197,94,0.65); }
        }
        .chain-block.blk-new {
            animation: blockPopIn 0.7s ease-out forwards;
            border-color: #4ade80 !important;
        }
        .chain-status-bar { margin-top: 8px; padding: 10px 14px; border-radius: 10px; font-size: 13px; display: none; }
    </style>
</head>
<body>
    <header class="header navbar-area">
        <div class="container" style="max-width:100%;">
            <nav class="navbar navbar-expand-lg">
                <a class="navbar-brand" href="<%=homeLink%>"><h2 style="color:#fff;">CryptoCurrency</h2></a>
                <button class="navbar-toggler" type="button" data-toggle="collapse"
                        data-target="#navbarSupportedContent" aria-controls="navbarSupportedContent"
                        aria-expanded="false" aria-label="Toggle navigation">
                    <span class="toggler-icon"></span>
                    <span class="toggler-icon"></span>
                    <span class="toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse sub-menu-bar" id="navbarSupportedContent">
                    <ul id="nav" class="navbar-nav ml-auto">
                        <li class="nav-item"><a class="page-scroll" href="<%=homeLink%>">Home</a></li>
                        <% if (isAdmin) { %>
                        <li class="nav-item"><a class="page-scroll" href="User_Approval.jsp">User Approval</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Transaction_List.jsp">Transaction List</a></li>
                        <li class="nav-item"><a class="page-scroll" href="View_Transaction.jsp">Flagged Txns</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Transaction_Graph.jsp">Graph</a></li>
                        <li class="nav-item"><a class="page-scroll active" href="Blockchain_Explorer.jsp">Blockchain</a></li>
                        <li class="nav-item"><a class="page-scroll" href="User_Details.jsp">User Details</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Admin_Manage.jsp">Manage</a></li>
                        <% } else { %>
                        <li class="nav-item"><a class="page-scroll" href="Transaction.jsp">Transaction</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Transaction_History.jsp">History</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Check_Transaction.jsp">Check Address</a></li>
                        <li class="nav-item"><a class="page-scroll" href="Transaction_Graph.jsp">Graph</a></li>
                        <li class="nav-item"><a class="page-scroll active" href="Blockchain_Explorer.jsp">Blockchain</a></li>
                        <li class="nav-item"><a class="page-scroll" href="User_Profile.jsp">Profile</a></li>
                        <% } %>
                        <li class="nav-item"><a class="page-scroll" href="index.jsp">Log Out</a></li>
                    </ul>
                </div>
            </nav>
        </div>
    </header>

    <section class="hero-section" style="padding: 120px 0 40px;">
        <div class="container">
            <h1 class="text-white" style="text-align:center;">Live Ganache Blockchain Explorer</h1>
            <p class="text-white" style="text-align:center; opacity:0.9;">
                Real-time view directly from the local Ethereum node (Ganache JSON-RPC) showing live balances, mined blocks, and transactions.
            </p>
        </div>
    </section>

    <section class="exp-section">
        <div class="container" style="max-width:1140px;">

            <div class="kpi-grid">
                <div class="kpi-card">
                    <div class="kpi-num" id="statStatus"><span class="badge-pill badge-normal">Loading...</span></div>
                    <div class="kpi-label" id="statRpc">127.0.0.1:7545</div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-num" id="statChain">-</div>
                    <div class="kpi-label">Chain ID</div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-num" id="statBlock">-</div>
                    <div class="kpi-label">Latest Block #</div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-num" id="statGas">-</div>
                    <div class="kpi-label">Gas Price (Gwei)</div>
                </div>
                <div class="kpi-card">
                    <div class="kpi-num" id="statAccts">-</div>
                    <div class="kpi-label">Funded Wallets</div>
                </div>
            </div>

            <% if (isAdmin) { %>
            <div class="panel-card">
                <div class="panel-header">
                    <h3>Send Live Demo Transaction on Ganache</h3>
                    <span style="font-size:12.5px; color:#64748b;">Mines a real Ethereum block on 127.0.0.1:7545 (no MetaMask needed)</span>
                </div>
                <form id="demoTxForm" class="demo-form">
                    <input type="hidden" id="csrfToken" value="<%= csrfToken %>">
                    <div class="demo-field">
                        <label for="fromSelect">From Wallet</label>
                        <select id="fromSelect" required></select>
                    </div>
                    <div class="demo-field">
                        <label for="toSelect">To Wallet</label>
                        <select id="toSelect" required></select>
                    </div>
                    <div class="demo-field" style="max-width:160px; min-width:120px;">
                        <label for="ethAmount">Amount (ETH)</label>
                        <input type="number" id="ethAmount" step="0.01" min="0.01" max="100" value="0.50" required>
                    </div>
                    <button type="submit" id="sendTxBtn" class="btn-exp" style="background:#16a34a;">Send &amp; Mine Block</button>
                </form>
                <div id="txResult" class="tx-result"></div>
            </div>
            <% } %>

            <!-- Visual Linked Blockchain -->
            <div class="panel-card">
                <div class="panel-header">
                    <div>
                        <h3>Visual Blockchain (Linked Blocks)</h3>
                        <span style="font-size:12.5px; color:#64748b;">Each block links cryptographically to its parent hash &mdash; click any block to inspect</span>
                    </div>
                    <% if (isAdmin) { %>
                    <div style="display:flex; gap:8px; flex-wrap:wrap;">
                        <button type="button" id="addBlockBtn" class="btn-exp" style="background:#7c3aed;">+ Add Block to Blockchain</button>
                        <button type="button" id="removeBlockBtn" class="btn-exp" style="background:#dc2626;" title="Demo rollback via Ganache evm_revert (real blockchains are immutable)">&minus; Remove Last Block</button>
                    </div>
                    <% } %>
                </div>
                <div style="font-size:11.5px; color:#64748b; margin-top:-6px; margin-bottom:6px;">
                    Note: Real blockchains are immutable; <b>Remove Last Block</b> uses Ganache snapshot rollback (<code>evm_revert</code>) for resetting live demos.
                </div>
                <div id="chainStatus" class="chain-status-bar"></div>
                <div id="chainVisual" class="chain-scroll">
                    <p style="color:#64748b; margin:0;">Loading chain visualization...</p>
                </div>
            </div>

            <!-- Visual Wallet Balance Chart -->
            <div class="panel-card">
                <div class="panel-header">
                    <h3>Wallet Balance Distribution (ETH)</h3>
                    <div style="font-size:12px;">
                        <span class="badge-pill badge-normal">Normal</span>
                        <span class="badge-pill badge-white">Whitelisted</span>
                        <span class="badge-pill badge-black">Blacklisted</span>
                    </div>
                </div>
                <div id="balanceChart">
                    <p style="color:#64748b; margin:0;">Loading balance chart...</p>
                </div>
            </div>

            <div class="panel-card">
                <div class="panel-header">
                    <h3>Live Ethereum Accounts</h3>
                    <div>
                        <span id="lastUpdated" style="font-size:12.5px; color:#64748b; margin-right:10px;"></span>
                        <button type="button" id="refreshBtn" class="btn-exp">Refresh</button>
                    </div>
                </div>
                <div style="overflow-x:auto;">
                    <table class="exp-table">
                        <thead>
                            <tr>
                                <th style="width:60px;">#</th>
                                <th>Ethereum Address</th>
                                <th style="width:150px;">Live Balance</th>
                                <th style="width:110px;">TX Count</th>
                                <th style="width:130px;">Security Tag</th>
                            </tr>
                        </thead>
                        <tbody id="accountsBody">
                            <tr><td colspan="5" style="text-align:center; padding:18px; color:#64748b;">Loading accounts from Ganache...</td></tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="panel-card">
                <div class="panel-header">
                    <h3 id="blocksHeading">Mined Blocks</h3>
                </div>
                <div id="blocksContainer">
                    <p style="text-align:center; color:#64748b; margin:0;">Loading blocks from Ganache...</p>
                </div>
            </div>

        </div>
    </section>

    <script>
    (function () {
        const isAdmin = <%= isAdmin ? "true" : "false" %>;
        let highlightNewBlock = null;

        function escHtml(s) {
            return String(s == null ? '' : s)
                .replace(/&/g, '&amp;').replace(/</g, '&lt;')
                .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
        }

        function shortAddr(a) {
            if (!a || a.length < 14) return a || '';
            return a.slice(0, 8) + '...' + a.slice(-6);
        }

        function tagBadge(tag) {
            if (tag === 'BLACKLISTED') return '<span class="badge-pill badge-black">Blacklisted</span>';
            if (tag === 'WHITELISTED') return '<span class="badge-pill badge-white">Whitelisted</span>';
            return '<span class="badge-pill badge-normal">Normal</span>';
        }

        async function loadBlockchain() {
            const statusEl = document.getElementById('statStatus');
            const rpcEl = document.getElementById('statRpc');
            try {
                const resp = await fetch('api/blockchain', { cache: 'no-store' });
                const data = await resp.json();
                rpcEl.textContent = data.rpcUrl || '127.0.0.1:7545';

                if (!data.connected) {
                    statusEl.innerHTML = '<span class="badge-pill badge-offline">OFFLINE</span>';
                    document.getElementById('accountsBody').innerHTML =
                        '<tr><td colspan="5" style="text-align:center; color:#b91c1c; padding:18px;">' + escHtml(data.error || 'Ganache offline') + '</td></tr>';
                    document.getElementById('blocksContainer').innerHTML =
                        '<p style="text-align:center; color:#b91c1c; margin:0;">Start Ganache on 127.0.0.1:7545 to inspect live blocks.</p>';
                    return;
                }

                statusEl.innerHTML = '<span class="badge-pill badge-online">CONNECTED</span>';
                document.getElementById('statChain').textContent = data.chainId;
                document.getElementById('statBlock').textContent = '#' + data.blockNumber;
                document.getElementById('statGas').textContent = data.gasPriceGwei;
                document.getElementById('statAccts').textContent = data.accounts.length;
                document.getElementById('lastUpdated').textContent = 'Updated ' + new Date().toLocaleTimeString();

                const body = document.getElementById('accountsBody');
                body.innerHTML = data.accounts.map(a =>
                    '<tr>' +
                    '<td>' + a.index + '</td>' +
                    '<td class="mono">' + escHtml(a.address) + '</td>' +
                    '<td><b>' + escHtml(a.balanceEth) + ' ETH</b></td>' +
                    '<td>' + a.txCount + '</td>' +
                    '<td>' + tagBadge(a.tag) + '</td>' +
                    '</tr>'
                ).join('');

                if (isAdmin) {
                    const fromSel = document.getElementById('fromSelect');
                    const toSel = document.getElementById('toSelect');
                    const prevFrom = fromSel.value;
                    const prevTo = toSel.value;
                    const opts = data.accounts.map(a =>
                        '<option value="' + escHtml(a.address) + '">#' + a.index + ' ' + shortAddr(a.address) +
                        ' (' + escHtml(a.balanceEth) + ' ETH)' + (a.tag === 'BLACKLISTED' ? ' [BLACKLISTED]' : '') + '</option>'
                    ).join('');
                    fromSel.innerHTML = opts;
                    toSel.innerHTML = opts;
                    if (prevFrom) fromSel.value = prevFrom;
                    else if (data.accounts.length > 0) fromSel.selectedIndex = 0;
                    if (prevTo) toSel.value = prevTo;
                    else if (data.accounts.length > 1) toSel.selectedIndex = 1;
                }

                const blocksEl = document.getElementById('blocksContainer');
                const chainEl = document.getElementById('chainVisual');
                const balChartEl = document.getElementById('balanceChart');

                // Build address -> tag lookup for flow pills
                const tagByAddr = {};
                data.accounts.forEach(a => { tagByAddr[a.address.toLowerCase()] = a.tag; });

                // 1) Render Visual Wallet Balance Bar Chart
                const maxBal = Math.max(1, ...data.accounts.map(a => parseFloat(a.balanceEth) || 0));
                const minBal = Math.min(...data.accounts.map(a => parseFloat(a.balanceEth) || 0));
                // Use slight zoom if balances are very close so tiny transfers (e.g. 0.5 ETH) are visually obvious
                const span = maxBal - minBal;
                balChartEl.innerHTML = data.accounts.map(a => {
                    const val = parseFloat(a.balanceEth) || 0;
                    const pct = (span > 0 && span < maxBal * 0.2)
                        ? (25 + ((val - minBal) / span) * 75)
                        : ((val / maxBal) * 100);
                    const cls = a.tag === 'BLACKLISTED' ? 'bal-black' : (a.tag === 'WHITELISTED' ? 'bal-white' : 'bal-normal');
                    return '<div class="bal-row">' +
                        '<div class="bal-label">#' + a.index + ' ' + shortAddr(a.address) + '</div>' +
                        '<div class="bal-track"><div class="bal-fill ' + cls + '" style="width:' + Math.max(12, pct).toFixed(1) + '%;">' +
                        escHtml(a.balanceEth) + ' ETH</div></div>' +
                        '<div class="bal-tag">' + tagBadge(a.tag) + '</div>' +
                        '</div>';
                }).join('');

                // 2) Render Visual Linked Blockchain (Genesis -> Latest)
                if (!data.blocks || data.blocks.length === 0) {
                    chainEl.innerHTML = '<p style="color:#64748b; margin:0;">No blocks found.</p>';
                } else {
                    const ordered = data.blocks.slice().reverse();
                    const maxGas = Math.max(21000, ...ordered.map(b => b.gasUsed || 0));
                    chainEl.innerHTML = ordered.map((b, idx) => {
                        const hasFlag = (b.transactions || []).some(t => t.flagged);
                        const isGenesis = b.number === 0;
                        const isNew = (highlightNewBlock !== null && b.number === highlightNewBlock);
                        const cls = (hasFlag ? 'blk-flagged' : (isGenesis ? 'blk-genesis' : '')) + (isNew ? ' blk-new' : '');
                        const gasPct = Math.min(100, Math.round(((b.gasUsed || 0) / maxGas) * 100));
                        const shortHash = b.hash ? (b.hash.slice(0, 10) + '...' + b.hash.slice(-4)) : 'n/a';
                        const linkArrow = idx > 0
                            ? '<div class="chain-link"><svg width="46" height="22" viewBox="0 0 46 22"><line x1="2" y1="11" x2="36" y2="11" stroke="' + (hasFlag ? '#dc2626' : (isNew ? '#16a34a' : '#0563db')) + '" stroke-width="3"/><polygon points="35,5 45,11 35,17" fill="' + (hasFlag ? '#dc2626' : (isNew ? '#16a34a' : '#0563db')) + '"/></svg><span>prevHash</span></div>'
                            : '';
                        return linkArrow +
                            '<div class="chain-block ' + cls + '" data-block="' + b.number + '">' +
                            '<div class="cb-title"><span>Block #' + b.number + '</span>' +
                            '<span style="font-size:10.5px; opacity:0.9;">' + (isNew ? 'NEW!' : (isGenesis ? 'GENESIS' : (hasFlag ? 'FLAGGED' : 'MINED'))) + '</span></div>' +
                            '<div class="cb-hash">' + escHtml(shortHash) + '</div>' +
                            '<div class="cb-meta"><span>' + b.txCount + ' TX</span><span>Gas: ' + b.gasUsed + '</span></div>' +
                            '<div class="cb-gas-bar"><div class="cb-gas-fill" style="width:' + (b.gasUsed > 0 ? Math.max(12, gasPct) : 4) + '%;"></div></div>' +
                            '</div>';
                    }).join('');

                    if (highlightNewBlock !== null) {
                        chainEl.scrollTo({ left: chainEl.scrollWidth, behavior: 'smooth' });
                        highlightNewBlock = null;
                    }

                    chainEl.querySelectorAll('.chain-block').forEach(el => {
                        el.addEventListener('click', () => {
                            const bNum = el.getAttribute('data-block');
                            chainEl.querySelectorAll('.chain-block').forEach(x => x.classList.remove('blk-active'));
                            el.classList.add('blk-active');
                            blocksEl.querySelectorAll('.block-box').forEach(x => x.classList.remove('block-highlight'));
                            const target = document.getElementById('block-card-' + bNum);
                            if (target) {
                                target.classList.add('block-highlight');
                                target.scrollIntoView({ behavior: 'smooth', block: 'center' });
                            }
                        });
                    });
                }

                // 3) Render Block Details with Visual TX Flow Pills
                const headingEl = document.getElementById('blocksHeading');
                if (headingEl) {
                    const totalBlocks = (data.blockNumber || 0) + 1;
                    headingEl.textContent = 'Mined Blocks (Showing ' + (data.blocks ? data.blocks.length : 0) + ' of ' + totalBlocks + ')';
                }
                if (!data.blocks || data.blocks.length === 0) {
                    blocksEl.innerHTML = '<p style="text-align:center; color:#64748b; margin:0;">No blocks found.</p>';
                } else {
                    blocksEl.innerHTML = data.blocks.map(b => {
                        const txHtml = (b.transactions && b.transactions.length > 0)
                            ? b.transactions.map(t => {
                                const fTag = tagByAddr[(t.from || '').toLowerCase()] || 'NORMAL';
                                const tTag = tagByAddr[(t.to || '').toLowerCase()] || 'NORMAL';
                                const fCls = fTag === 'BLACKLISTED' ? 'node-black' : (fTag === 'WHITELISTED' ? 'node-white' : '');
                                const tCls = tTag === 'BLACKLISTED' ? 'node-black' : (tTag === 'WHITELISTED' ? 'node-white' : '');
                                const arrowColor = t.flagged ? '#dc2626' : '#0563db';
                                return '<div class="tx-item ' + (t.flagged ? 'tx-flagged' : '') + '">' +
                                    '<div style="margin-bottom:4px;"><b>Tx:</b> <span class="mono">' + escHtml(t.hash) + '</span>' +
                                    (t.flagged ? ' <span class="badge-pill badge-black">FLAGGED WALLET</span>' : '') + '</div>' +
                                    '<div class="tx-flow">' +
                                    '<span class="tx-node ' + fCls + '">' + escHtml(shortAddr(t.from)) + (fTag !== 'NORMAL' ? ' [' + fTag + ']' : '') + '</span>' +
                                    '<span class="tx-arrow ' + (t.flagged ? 'arrow-flag' : '') + '">' +
                                    '<span>' + escHtml(t.valueEth) + ' ETH</span>' +
                                    '<svg width="64" height="12" viewBox="0 0 64 12"><line x1="0" y1="6" x2="54" y2="6" stroke="' + arrowColor + '" stroke-width="2.5"/><polygon points="53,1 63,6 53,11" fill="' + arrowColor + '"/></svg>' +
                                    '</span>' +
                                    '<span class="tx-node ' + tCls + '">' + escHtml(shortAddr(t.to)) + (tTag !== 'NORMAL' ? ' [' + tTag + ']' : '') + '</span>' +
                                    '</div></div>';
                            }).join('')
                            : '<div style="font-size:12.5px; color:#64748b;">No transactions in this block (genesis / empty block).</div>';

                        return '<div class="block-box" id="block-card-' + b.number + '">' +
                            '<div class="block-head">' +
                            '<div><b>Block #' + b.number + '</b> &nbsp;|&nbsp; <span style="color:#64748b;">' + escHtml(b.timestamp) + '</span></div>' +
                            '<div><b>Gas Used:</b> ' + b.gasUsed + ' &nbsp;|&nbsp; <b>TXs:</b> ' + b.txCount + '</div>' +
                            '</div>' +
                            '<div class="mono" style="color:#475569; margin-bottom:6px;">Hash: ' + escHtml(b.hash) + '</div>' +
                            txHtml +
                            '</div>';
                    }).join('');
                }
            } catch (err) {
                statusEl.innerHTML = '<span class="badge-pill badge-offline">ERROR</span>';
                document.getElementById('blocksContainer').innerHTML =
                    '<p style="text-align:center; color:#b91c1c;">Failed to load blockchain data: ' + escHtml(err.message) + '</p>';
            }
        }

        document.getElementById('refreshBtn').addEventListener('click', loadBlockchain);

        if (isAdmin) {
            const addBlockBtn = document.getElementById('addBlockBtn');
            const removeBlockBtn = document.getElementById('removeBlockBtn');
            const chainStatus = document.getElementById('chainStatus');
            addBlockBtn.addEventListener('click', async function () {
                addBlockBtn.disabled = true;
                addBlockBtn.textContent = 'Mining Block...';
                chainStatus.style.display = 'none';
                try {
                    const params = new URLSearchParams({
                        csrfToken: document.getElementById('csrfToken').value,
                        action: 'mine_block'
                    });
                    const resp = await fetch('api/blockchain', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        body: params.toString()
                    });
                    const res = await resp.json();
                    if (res.ok) {
                        highlightNewBlock = res.blockNumber;
                        chainStatus.className = 'chain-status-bar tx-ok';
                        chainStatus.innerHTML = '<b>New Block #' + res.blockNumber + ' Added to Blockchain!</b>' +
                            ' | Hash: <span class="mono">' + escHtml(res.hash) + '</span>' +
                            ' | Linked to Parent: <span class="mono">' + escHtml(res.parentHash) + '</span>';
                        chainStatus.style.display = 'block';
                        await loadBlockchain();
                    } else {
                        chainStatus.className = 'chain-status-bar tx-err';
                        chainStatus.textContent = 'Failed to mine block: ' + (res.error || 'Unknown error');
                        chainStatus.style.display = 'block';
                    }
                } catch (err) {
                    chainStatus.className = 'chain-status-bar tx-err';
                    chainStatus.textContent = 'Request failed: ' + err.message;
                    chainStatus.style.display = 'block';
                } finally {
                    addBlockBtn.disabled = false;
                    addBlockBtn.textContent = '+ Add Block to Blockchain';
                }
            });

            removeBlockBtn.addEventListener('click', async function () {
                removeBlockBtn.disabled = true;
                removeBlockBtn.textContent = 'Removing...';
                chainStatus.style.display = 'none';
                try {
                    const params = new URLSearchParams({
                        csrfToken: document.getElementById('csrfToken').value,
                        action: 'revert_block'
                    });
                    const resp = await fetch('api/blockchain', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        body: params.toString()
                    });
                    const res = await resp.json();
                    if (res.ok) {
                        highlightNewBlock = null;
                        chainStatus.className = 'chain-status-bar tx-ok';
                        chainStatus.innerHTML = '<b>Last Block Removed (Demo Rollback)!</b> Chain reverted cleanly to <b>Block #' + res.blockNumber + '</b> via Ganache <code>evm_revert</code>.';
                        chainStatus.style.display = 'block';
                        await loadBlockchain();
                    } else {
                        chainStatus.className = 'chain-status-bar tx-err';
                        chainStatus.textContent = res.error || 'Unable to remove block.';
                        chainStatus.style.display = 'block';
                    }
                } catch (err) {
                    chainStatus.className = 'chain-status-bar tx-err';
                    chainStatus.textContent = 'Request failed: ' + err.message;
                    chainStatus.style.display = 'block';
                } finally {
                    removeBlockBtn.disabled = false;
                    removeBlockBtn.innerHTML = '&minus; Remove Last Block';
                }
            });

            document.getElementById('demoTxForm').addEventListener('submit', async function (e) {
                e.preventDefault();
                const btn = document.getElementById('sendTxBtn');
                const out = document.getElementById('txResult');
                btn.disabled = true;
                btn.textContent = 'Mining...';
                out.style.display = 'none';
                try {
                    const params = new URLSearchParams({
                        csrfToken: document.getElementById('csrfToken').value,
                        from: document.getElementById('fromSelect').value,
                        to: document.getElementById('toSelect').value,
                        ethAmount: document.getElementById('ethAmount').value
                    });
                    const resp = await fetch('api/blockchain', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        body: params.toString()
                    });
                    const res = await resp.json();
                    if (res.ok) {
                        highlightNewBlock = res.blockNumber;
                        out.className = 'tx-result tx-ok';
                        out.innerHTML = '<b>Block Mined!</b> Block #' + res.blockNumber +
                            ' | Gas Used: ' + res.gasUsed +
                            '<br>Tx Hash: <span class="mono">' + escHtml(res.txHash) + '</span>';
                        out.style.display = 'block';
                        await loadBlockchain();
                    } else {
                        out.className = 'tx-result tx-err';
                        out.textContent = 'Transaction failed: ' + (res.error || 'Unknown error');
                        out.style.display = 'block';
                    }
                } catch (err) {
                    out.className = 'tx-result tx-err';
                    out.textContent = 'Request failed: ' + err.message;
                    out.style.display = 'block';
                } finally {
                    btn.disabled = false;
                    btn.textContent = 'Send & Mine Block';
                }
            });
        }

        loadBlockchain();
    })();
    </script>

    <script src="assets/js/bootstrap.bundle-5.0.0.alpha-1-min.js"></script>
    <script src="assets/js/wow.min.js"></script>
    <script src="assets/js/main.js"></script>
</body>
</html>

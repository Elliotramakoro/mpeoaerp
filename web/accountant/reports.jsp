<%-- web/accountant/reports.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.SaleDAO, mpeoa.dao.ExpenseDAO, mpeoa.dao.PurchaseDAO, mpeoa.models.Purchase, java.util.*, java.text.*, java.math.BigDecimal, java.sql.*" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Accountant".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    SaleDAO saleDAO = new SaleDAO();
    ExpenseDAO expenseDAO = new ExpenseDAO();
    PurchaseDAO purchaseDAO = new PurchaseDAO();
    
    // Date range parameters
    String startDateParam = request.getParameter("startDate");
    String endDateParam = request.getParameter("endDate");
    String reportType = request.getParameter("type");
    if (reportType == null) reportType = "monthly";
    
    java.sql.Date endDate = new java.sql.Date(System.currentTimeMillis());
    Calendar cal = Calendar.getInstance();
    
    if (startDateParam != null && !startDateParam.isEmpty() && endDateParam != null && !endDateParam.isEmpty()) {
        startDateParam = startDateParam;
        endDateParam = endDateParam;
    } else {
        switch (reportType) {
            case "weekly":
                cal.add(Calendar.DAY_OF_MONTH, -7);
                break;
            case "monthly":
                cal.add(Calendar.MONTH, -1);
                break;
            case "quarterly":
                cal.add(Calendar.MONTH, -3);
                break;
            case "yearly":
                cal.add(Calendar.YEAR, -1);
                break;
            default:
                cal.add(Calendar.MONTH, -1);
                reportType = "monthly";
        }
        startDateParam = new java.sql.Date(cal.getTimeInMillis()).toString();
        endDateParam = endDate.toString();
    }
    
    java.sql.Date startDate = java.sql.Date.valueOf(startDateParam);
    java.sql.Date reportEndDate = java.sql.Date.valueOf(endDateParam);
    
    // Fetch financial data
    BigDecimal totalRevenue = saleDAO.getTotalSalesByDateRange(startDate, reportEndDate);
    if (totalRevenue == null) totalRevenue = BigDecimal.ZERO;
    
    BigDecimal totalExpenses = expenseDAO.getTotalExpensesByDateRange(startDate, reportEndDate);
    if (totalExpenses == null) totalExpenses = BigDecimal.ZERO;
    
    BigDecimal netProfit = totalRevenue.subtract(totalExpenses);
    BigDecimal profitMargin = totalRevenue.compareTo(BigDecimal.ZERO) > 0 ? 
        netProfit.divide(totalRevenue, 4, BigDecimal.ROUND_HALF_UP).multiply(new BigDecimal(100)) : BigDecimal.ZERO;
    
    int transactionCount = saleDAO.getTransactionCountByDateRange(startDate, reportEndDate);
    BigDecimal avgTransaction = transactionCount > 0 ? totalRevenue.divide(new BigDecimal(transactionCount), 2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO;
    
    // Daily breakdown
    List<Object[]> dailySales = saleDAO.getDailySalesForPeriod(startDate, reportEndDate);
    
    // Expenses by category
    List<Object[]> expensesByCategory = expenseDAO.getExpensesByCategoryForPeriod(startDate, reportEndDate);
    
    // Purchase orders (outstanding payments)
    List<Purchase> pendingPurchases = purchaseDAO.getPendingPurchases();
    BigDecimal totalOutstanding = BigDecimal.ZERO;
    for (Purchase p : pendingPurchases) {
        totalOutstanding = totalOutstanding.add(p.getTotalAmount());
    }
    
    DecimalFormat df = new DecimalFormat("#,##0.00");
    DecimalFormat pf = new DecimalFormat("#,##0.0");
    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");
    
    // Chart data strings
    StringBuilder salesLabels = new StringBuilder();
    StringBuilder salesValues = new StringBuilder();
    for (Object[] row : dailySales) {
        salesLabels.append("'").append(row[0]).append("',");
        salesValues.append(row[1]).append(",");
    }
    
    StringBuilder categoryLabels = new StringBuilder();
    StringBuilder categoryValues = new StringBuilder();
    for (Object[] row : expensesByCategory) {
        categoryLabels.append("'").append(row[0]).append("',");
        categoryValues.append(row[1]).append(",");
    }
    
    // Build initials
    String initials = "A";
    String accountantName = loggedInUser.getFullName();
    if (accountantName != null && !accountantName.trim().isEmpty()) {
        String[] parts = accountantName.trim().split("\\s+");
        if (parts.length >= 2) initials = "" + parts[0].charAt(0) + parts[1].charAt(0);
        else initials = "" + parts[0].charAt(0);
        initials = initials.toUpperCase();
    }
    
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Financial Reports - Accountant Portal</title>
    
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet"/>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@600;700;800&family=DM+Sans:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    
    <style>
        :root {
            --cream: #F5F0E6;
            --cream-dark: #EDE6D4;
            --cream-border: #DDD8CE;
            --gold: #C8923A;
            --navy: #12223A;
            --white: #FFFFFF;
            --text-muted: #6B6670;
            --success: #2E7D52;
            --danger: #C0392B;
            --warning: #D4A42B;
            --info: #17A2B8;
            --radius: 12px;
        }
        body { font-family: 'DM Sans', sans-serif; background: var(--cream); color: var(--navy); }
        
        /* Sidebar */
        .sidebar {
            position: fixed; top: 0; left: 0; width: 260px; height: 100vh;
            background: var(--navy); display: flex; flex-direction: column; z-index: 1040;
            transition: transform 0.32s;
        }
        @media (max-width: 991.98px) { .sidebar { transform: translateX(-100%); } .sidebar.open { transform: translateX(0); } }
        .sidebar-brand {
            padding: 24px 20px 20px; border-bottom: 1px solid rgba(255,255,255,0.07);
            display: flex; align-items: center; gap: 12px;
        }
        .sidebar-logo {
            width: 40px; height: 40px; border-radius: 50%;
            border: 1.5px solid rgba(200,146,58,0.5);
            background: rgba(200,146,58,0.12);
            display: flex; align-items: center; justify-content: center;
            font-family: 'Playfair Display', serif;
            font-size: 1.1rem; font-weight: 700;
            color: #DBA85A;
        }
        .sidebar-brand-name { font-family: 'Playfair Display', serif; font-size: 0.92rem; font-weight: 700; color: white; }
        .sidebar-brand-sub { font-size: 0.68rem; color: rgba(255,255,255,0.38); text-transform: uppercase; }
        .nav-section-label {
            font-size: 0.65rem; font-weight: 600; letter-spacing: 0.12em;
            text-transform: uppercase; color: rgba(255,255,255,0.28); padding: 18px 20px 6px;
        }
        .sidebar-nav { padding: 8px 0; flex: 1; }
        .nav-item-link {
            display: flex; align-items: center; gap: 12px; padding: 11px 20px;
            color: rgba(255,255,255,0.60); text-decoration: none;
            font-size: 0.88rem; font-weight: 500;
            border-left: 3px solid transparent;
        }
        .nav-item-link:hover { color: white; background: rgba(255,255,255,0.05); }
        .nav-item-link.active { color: #DBA85A; background: rgba(200,146,58,0.10); border-left-color: var(--gold); font-weight: 600; }
        .sidebar-footer {
            padding: 16px 20px; border-top: 1px solid rgba(255,255,255,0.07);
            display: flex; align-items: center; gap: 10px; margin-top: auto;
        }
        .sidebar-avatar {
            width: 34px; height: 34px; border-radius: 50%;
            background: rgba(200,146,58,0.10);
            border: 1.5px solid rgba(200,146,58,0.4);
            display: flex; align-items: center; justify-content: center;
            font-size: 0.8rem; font-weight: 700; color: #DBA85A;
        }
        .sidebar-admin-name { font-size: 0.8rem; font-weight: 600; color: rgba(255,255,255,0.8); }
        .sidebar-admin-role { font-size: 0.67rem; color: rgba(255,255,255,0.35); text-transform: uppercase; }
        .sidebar-logout { margin-left: auto; color: rgba(255,255,255,0.3); font-size: 1rem; text-decoration: none; }
        .sidebar-overlay { display: none; position: fixed; inset: 0; background: rgba(18,34,58,0.55); z-index: 1039; }
        .sidebar-overlay.show { display: block; }
        .sidebar-close { display: none; position: absolute; top: 18px; right: 14px; background: none; border: none; color: rgba(255,255,255,0.5); font-size: 1.4rem; cursor: pointer; }
        @media (max-width: 991.98px) { .sidebar-close { display: block; } }
        
        .main-wrap { margin-left: 260px; min-height: 100vh; }
        @media (max-width: 991.98px) { .main-wrap { margin-left: 0; } }
        
        .topbar {
            height: 64px; background: rgba(245,240,230,0.92); backdrop-filter: blur(12px);
            border-bottom: 1px solid var(--cream-border); padding: 0 28px;
            display: flex; align-items: center; gap: 16px; position: sticky; top: 0; z-index: 100;
        }
        .burger-btn { display: none; background: none; border: none; color: var(--navy); font-size: 1.35rem; cursor: pointer; }
        @media (max-width: 991.98px) { .burger-btn { display: flex; } }
        .topbar-title { font-family: 'Playfair Display', serif; font-size: 1.15rem; font-weight: 700; color: var(--navy); flex: 1; }
        .topbar-avatar { width: 36px; height: 36px; border-radius: 50%; background: var(--navy); display: flex; align-items: center; justify-content: center; font-size: 0.8rem; font-weight: 700; color: #DBA85A; border: 2px solid var(--cream-border); }
        
        .page-body { padding: 28px; }
        .content-card {
            background: var(--white); border-radius: var(--radius); border: 1px solid var(--cream-border);
            overflow: hidden; margin-bottom: 24px;
        }
        .card-header-bar {
            padding: 16px 20px; border-bottom: 1px solid var(--cream-border);
            background: var(--cream-dark);
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap;
        }
        .card-header-title {
            font-family: 'Playfair Display', serif; font-size: 0.95rem; font-weight: 700;
            margin: 0; display: flex; align-items: center; gap: 8px;
        }
        .btn-sm-outline {
            background: transparent; border: 1px solid var(--cream-border);
            color: var(--navy); padding: 5px 12px; border-radius: 6px;
            font-size: 0.7rem; font-weight: 600; text-decoration: none;
        }
        .btn-sm-outline:hover { border-color: var(--gold); background: rgba(200,146,58,0.10); color: var(--gold); }
        .data-table { width: 100%; border-collapse: collapse; font-size: 0.8rem; }
        .data-table th { background: var(--cream); padding: 12px 16px; font-size: 0.7rem; font-weight: 600; text-transform: uppercase; border-bottom: 1px solid var(--cream-border); }
        .data-table td { padding: 12px 16px; border-bottom: 1px solid var(--cream-border); }
        .stat-card {
            background: var(--white); border-radius: var(--radius); border: 1px solid var(--cream-border);
            padding: 20px; text-align: center;
            height: 100%;
        }
        .stat-value { font-family: 'Playfair Display', serif; font-size: 1.5rem; font-weight: 700; }
        .filter-group { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
        .date-input { padding: 6px 10px; border: 1px solid var(--cream-border); border-radius: 6px; font-size: 0.8rem; }
        .profit-loss-row { display: flex; justify-content: space-between; padding: 10px 0; border-bottom: 1px solid var(--cream-border); }
        .profit-loss-total { font-weight: 700; font-size: 1.1rem; margin-top: 10px; padding-top: 10px; border-top: 2px solid var(--cream-border); }
    </style>
</head>
<body>

<div class="sidebar-overlay" id="sidebarOverlay" onclick="closeSidebar()"></div>

<aside class="sidebar" id="sidebar">
    <button class="sidebar-close" onclick="closeSidebar()"><i class="bi bi-x-lg"></i></button>
    <div class="sidebar-brand">
        <div class="sidebar-logo">MS</div>
        <div>
            <div class="sidebar-brand-name">Mpeoa Supermarket</div>
            <div class="sidebar-brand-sub">Finance Portal</div>
        </div>
    </div>
    <nav class="sidebar-nav">
        <div class="nav-section-label">Main</div>
        <a href="<%= contextPath %>/accountant/dashboard.jsp" class="nav-item-link"><i class="bi bi-grid-1x2-fill"></i> Dashboard</a>
        <div class="nav-section-label">Financial</div>
        <a href="<%= contextPath %>/accountant/expenses.jsp" class="nav-item-link"><i class="bi bi-wallet2"></i> Expenses</a>
        <a href="<%= contextPath %>/accountant/sales.jsp" class="nav-item-link"><i class="bi bi-receipt"></i> Sales</a>
        <a href="<%= contextPath %>/accountant/suppliers.jsp" class="nav-item-link"><i class="bi bi-truck"></i> Suppliers</a>
        <div class="nav-section-label">Reports</div>
        <a href="<%= contextPath %>/accountant/reports.jsp" class="nav-item-link active"><i class="bi bi-graph-up"></i> Financial Reports</a>
        <a href="<%= contextPath %>/accountant/analytics.jsp" class="nav-item-link"><i class="bi bi-bar-chart-steps"></i> Analytics</a>
        <a href="<%= contextPath %>/accountant/bi_dashboard.jsp" class="nav-item-link"><i class="bi bi-bar-chart-line-fill"></i> BI Dashboard</a>
    </nav>
    <div class="sidebar-footer">
        <div class="sidebar-avatar"><%= initials %></div>
        <div>
            <div class="sidebar-admin-name"><%= accountantName != null ? accountantName : "Accountant" %></div>
            <div class="sidebar-admin-role">Accountant</div>
        </div>
        <a href="<%= contextPath %>/logout" class="sidebar-logout" title="Logout"><i class="bi bi-box-arrow-right"></i></a>
    </div>
</aside>

<div class="main-wrap">
    <header class="topbar">
        <button class="burger-btn" onclick="openSidebar()"><i class="bi bi-list"></i></button>
        <span class="topbar-title">Financial Reports</span>
        <div class="topbar-avatar"><%= initials %></div>
    </header>

    <main class="page-body">
        <!-- Filter Section -->
        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-funnel-fill"></i> Report Filters</h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <form method="get" action="" class="filter-group">
                    <div class="filter-group">
                        <label class="form-label">Period:</label>
                        <select name="type" class="date-input" onchange="this.form.submit()">
                            <option value="weekly" <%= "weekly".equals(reportType) ? "selected" : "" %>>Last 7 Days</option>
                            <option value="monthly" <%= "monthly".equals(reportType) ? "selected" : "" %>>Last Month</option>
                            <option value="quarterly" <%= "quarterly".equals(reportType) ? "selected" : "" %>>Last Quarter</option>
                            <option value="yearly" <%= "yearly".equals(reportType) ? "selected" : "" %>>Last Year</option>
                        </select>
                    </div>
                    <div class="filter-group">
                        <label class="form-label">From:</label>
                        <input type="date" name="startDate" class="date-input" value="<%= startDateParam %>">
                    </div>
                    <div class="filter-group">
                        <label class="form-label">To:</label>
                        <input type="date" name="endDate" class="date-input" value="<%= endDateParam %>">
                    </div>
                    <button type="submit" class="btn-sm-outline">Apply Filter</button>
                    <a href="<%= contextPath %>/accountant/reports.jsp" class="btn-sm-outline">Reset</a>
                </form>
            </div>
        </div>

        <!-- Summary Cards -->
        <div class="row g-3 mb-4">
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-value">R <%= df.format(totalRevenue) %></div>
                    <div class="stat-label">Total Revenue</div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-value" style="color: var(--danger);">R <%= df.format(totalExpenses) %></div>
                    <div class="stat-label">Total Expenses</div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-value" style="color: var(--success);">R <%= df.format(netProfit) %></div>
                    <div class="stat-label">Net Profit</div>
                    <div class="small text-success"><%= pf.format(profitMargin) %>% margin</div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card">
                    <div class="stat-value">R <%= df.format(totalOutstanding) %></div>
                    <div class="stat-label">Outstanding Payments</div>
                    <div class="small text-warning"><%= pendingPurchases.size() %> pending orders</div>
                </div>
            </div>
        </div>

        <!-- Report Period Info -->
        <div class="alert alert-info" style="background: var(--info-pale); border-color: var(--info-pale); color: var(--info);">
            <i class="bi bi-calendar-range-fill"></i> Report Period: <%= sdf.format(startDate) %> to <%= sdf.format(reportEndDate) %>
        </div>

        <!-- Profit & Loss Statement -->
        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-file-text-fill"></i> Profit & Loss Statement</h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <div class="row">
                    <div class="col-md-6">
                        <h5>Revenue</h5>
                        <div class="profit-loss-row">
                            <span>Sales Revenue</span>
                            <span class="text-success">R <%= df.format(totalRevenue) %></span>
                        </div>
                        <div class="profit-loss-row">
                            <span>Total Revenue</span>
                            <span class="fw-bold">R <%= df.format(totalRevenue) %></span>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <h5>Expenses</h5>
                        <% if (expensesByCategory != null && !expensesByCategory.isEmpty()) { 
                            for (Object[] row : expensesByCategory) { %>
                        <div class="profit-loss-row">
                            <span><%= row[0] %></span>
                            <span class="text-danger">R <%= df.format((BigDecimal) row[1]) %></span>
                        </div>
                        <% } } %>
                        <div class="profit-loss-row">
                            <span>Total Expenses</span>
                            <span class="fw-bold text-danger">R <%= df.format(totalExpenses) %></span>
                        </div>
                    </div>
                </div>
                <div class="profit-loss-total">
                    <div class="d-flex justify-content-between">
                        <span><strong>NET PROFIT</strong></span>
                        <span class="<%= netProfit.compareTo(BigDecimal.ZERO) >= 0 ? "text-success" : "text-danger" %> fw-bold">
                            R <%= df.format(netProfit) %>
                        </span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Sales Trend Chart -->
        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-activity"></i> Sales Trend</h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <canvas id="salesChart" style="height: 300px; width: 100%;"></canvas>
            </div>
        </div>

        <div class="row g-3">
            <!-- Expenses by Category -->
            <div class="col-md-6">
                <div class="content-card">
                    <div class="card-header-bar">
                        <h2 class="card-header-title"><i class="bi bi-pie-chart-fill"></i> Expenses by Category</h2>
                    </div>
                    <div class="card-body" style="padding: 20px;">
                        <canvas id="expenseChart" style="height: 250px;"></canvas>
                        <div class="mt-3">
                            <table class="data-table">
                                <thead>
                                    <tr><th>Category</th><th>Amount</th><th>% of Total</th></tr>
                                </thead>
                                <tbody>
                                    <% if (expensesByCategory != null && !expensesByCategory.isEmpty()) { 
                                        for (Object[] row : expensesByCategory) {
                                            BigDecimal amount = (BigDecimal) row[1];
                                            double percent = totalExpenses.compareTo(BigDecimal.ZERO) > 0 ? 
                                                amount.divide(totalExpenses, 4, BigDecimal.ROUND_HALF_UP).multiply(new BigDecimal(100)).doubleValue() : 0;
                                    %>
                                        <tr>
                                            <td><%= row[0] %></td>
                                            <td>R <%= df.format(amount) %></td>
                                            <td><%= String.format("%.1f", percent) %>%</td>
                                        </tr>
                                    <% } } else { %>
                                        <tr><td colspan="3" class="empty-state">No expense data available</td></tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Daily Breakdown Table -->
            <div class="col-md-6">
                <div class="content-card">
                    <div class="card-header-bar">
                        <h2 class="card-header-title"><i class="bi bi-table"></i> Daily Breakdown</h2>
                    </div>
                    <div class="card-body" style="padding: 0;">
                        <div style="overflow-x: auto; max-height: 400px;">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>Date</th>
                                        <th>Revenue (R)</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% if (dailySales != null && !dailySales.isEmpty()) { 
                                        for (Object[] row : dailySales) { %>
                                    <tr>
                                        <td><%= row[0] %></td>
                                        <td>R <%= df.format((BigDecimal) row[1]) %></td>
                                        <td><span class="badge-success">Recorded</span></td>
                                    </tr>
                                    <% } } else { %>
                                        <tr><td colspan="3" class="empty-state">No daily data available</td></tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function openSidebar() {
        document.getElementById('sidebar').classList.add('open');
        document.getElementById('sidebarOverlay').classList.add('show');
        document.body.style.overflow = 'hidden';
    }
    function closeSidebar() {
        document.getElementById('sidebar').classList.remove('open');
        document.getElementById('sidebarOverlay').classList.remove('show');
        document.body.style.overflow = '';
    }
    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') closeSidebar();
    });

    // Sales Trend Chart
    const salesLabels = [<%= salesLabels.toString().replaceAll(",$", "") %>];
    const salesData = [<%= salesValues.toString().replaceAll(",$", "") %>];
    
    if (salesLabels.length > 0) {
        new Chart(document.getElementById('salesChart'), {
            type: 'line',
            data: {
                labels: salesLabels,
                datasets: [{
                    label: 'Daily Revenue (R)',
                    data: salesData,
                    borderColor: '#C8923A',
                    backgroundColor: 'rgba(200,146,58,0.1)',
                    tension: 0.4,
                    fill: true,
                    pointRadius: 4,
                    pointHoverRadius: 6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                plugins: {
                    tooltip: {
                        callbacks: {
                            label: function(ctx) {
                                return 'R ' + Number(ctx.raw).toLocaleString('en-ZA', {minimumFractionDigits: 2});
                            }
                        }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            callback: function(v) {
                                if (v >= 1000000) return 'R ' + (v/1000000).toFixed(1) + 'M';
                                if (v >= 1000) return 'R ' + (v/1000).toFixed(0) + 'K';
                                return 'R ' + v;
                            }
                        }
                    }
                }
            }
        });
    }

    // Expense Chart
    const expenseLabels = [<%= categoryLabels.toString().replaceAll(",$", "") %>];
    const expenseData = [<%= categoryValues.toString().replaceAll(",$", "") %>];
    const expenseColors = ['#C8923A', '#2E7D52', '#D4A42B', '#C0392B', '#17A2B8', '#AB47BC', '#42A5F5', '#66BB6A'];
    
    if (expenseLabels.length > 0) {
        new Chart(document.getElementById('expenseChart'), {
            type: 'doughnut',
            data: {
                labels: expenseLabels,
                datasets: [{
                    data: expenseData,
                    backgroundColor: expenseColors.slice(0, expenseLabels.length),
                    borderWidth: 0,
                    hoverOffset: 5
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                cutout: '60%',
                plugins: {
                    legend: {
                        position: 'bottom',
                        labels: { font: { size: 10 } }
                    },
                    tooltip: {
                        callbacks: {
                            label: function(ctx) {
                                let value = ctx.raw;
                                let total = ctx.dataset.data.reduce((a,b) => a + b, 0);
                                let percent = ((value / total) * 100).toFixed(1);
                                return 'R ' + value.toLocaleString('en-ZA', {minimumFractionDigits: 2}) + ' (' + percent + '%)';
                            }
                        }
                    }
                }
            }
        });
    }
</script>
</body>
</html>


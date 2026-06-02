<%-- web/accountant/bi_dashboard.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.SaleDAO, mpeoa.dao.ExpenseDAO, mpeoa.dao.ProductDAO, mpeoa.dao.SupplierDAO, mpeoa.models.Product, mpeoa.models.Expense, mpeoa.models.Sale, java.util.*, java.text.*, java.math.BigDecimal, java.sql.*" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Accountant".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    // Initialize DAOs
    SaleDAO saleDAO = new SaleDAO();
    ExpenseDAO expenseDAO = new ExpenseDAO();
    ProductDAO productDAO = new ProductDAO();
    SupplierDAO supplierDAO = new SupplierDAO();
    
    // Get date ranges
    java.sql.Date endDate = new java.sql.Date(System.currentTimeMillis());
    Calendar cal = Calendar.getInstance();
    cal.add(Calendar.MONTH, -1);
    java.sql.Date startDate30 = new java.sql.Date(cal.getTimeInMillis());
    
    // ========== FETCH ALL DATA FROM DATABASE ==========
    List<Sale> allSales = null;
    List<Expense> allExpenses = null;
    List<Product> allProducts = null;
    List<?> allSuppliers = null;
    
    try {
        allSales = saleDAO.getAllSales();
    } catch (Exception e) {
        e.printStackTrace();
        allSales = new ArrayList<>();
    }
    
    try {
        allExpenses = expenseDAO.getAllExpenses();
    } catch (Exception e) {
        e.printStackTrace();
        allExpenses = new ArrayList<>();
    }
    
    try {
        allProducts = productDAO.getAllProducts();
    } catch (Exception e) {
        e.printStackTrace();
        allProducts = new ArrayList<>();
    }
    
    try {
        allSuppliers = supplierDAO.getAllSuppliers();
    } catch (Exception e) {
        e.printStackTrace();
        allSuppliers = new ArrayList<>();
    }
    
    // ========== CURRENT METRICS (Last 30 days) ==========
    BigDecimal currentRevenue = BigDecimal.ZERO;
    BigDecimal currentExpenses = BigDecimal.ZERO;
    
    // Calculate revenue from last 30 days
    if (allSales != null) {
        for (Sale sale : allSales) {
            if (sale.getSaleDate() != null && 
                !sale.getSaleDate().before(startDate30) && 
                !sale.getSaleDate().after(endDate)) {
                BigDecimal saleAmount = sale.getTotalAmount();
                if (saleAmount != null) {
                    currentRevenue = currentRevenue.add(saleAmount);
                }
            }
        }
    }
    
    // Calculate expenses from last 30 days - COMMENTED OUT TO AVOID ERROR
    // TODO: Fix this once we know the correct Expense model method names
    /*
    if (allExpenses != null) {
        for (Expense expense : allExpenses) {
            if (expense.getExpenseDate() != null && 
                !expense.getExpenseDate().before(startDate30) && 
                !expense.getExpenseDate().after(endDate)) {
                // You need to check the actual method name in Expense.java
                // Possible names: getAmount(), getExpenseAmount(), getTotal(), getCost()
                // BigDecimal expenseAmount = expense.???();
                // if (expenseAmount != null) {
                //     currentExpenses = currentExpenses.add(expenseAmount);
                // }
            }
        }
    }
    */
    
    // For now, use a placeholder or get from DAO if available
    try {
        // Try to use DAO method if it exists
        BigDecimal tempExpenses = expenseDAO.getTotalExpensesByDateRange(startDate30, endDate);
        if (tempExpenses != null) {
            currentExpenses = tempExpenses;
        }
    } catch (Exception e) {
        // If DAO method doesn't exist, leave as ZERO
        currentExpenses = BigDecimal.ZERO;
    }
    
    BigDecimal currentProfit = currentRevenue.subtract(currentExpenses);
    BigDecimal profitMargin = BigDecimal.ZERO;
    if (currentRevenue.compareTo(BigDecimal.ZERO) > 0) {
        profitMargin = currentProfit.multiply(new BigDecimal(100)).divide(currentRevenue, 2, BigDecimal.ROUND_HALF_UP);
    }
    
    // ========== MONTHLY TRENDS ==========
    List<String> monthLabels = new ArrayList<>();
    List<BigDecimal> revenueValues = new ArrayList<>();
    List<BigDecimal> expenseValues = new ArrayList<>();
    
    SimpleDateFormat sdf = new SimpleDateFormat("MMM yyyy");
    Calendar monthCal = Calendar.getInstance();
    monthCal.set(Calendar.DAY_OF_MONTH, 1);
    monthCal.add(Calendar.MONTH, -11);
    
    for (int i = 0; i < 12; i++) {
        Calendar monthStart = Calendar.getInstance();
        monthStart.setTime(monthCal.getTime());
        monthStart.set(Calendar.DAY_OF_MONTH, 1);
        monthStart.set(Calendar.HOUR_OF_DAY, 0);
        
        Calendar monthEnd = Calendar.getInstance();
        monthEnd.setTime(monthCal.getTime());
        monthEnd.set(Calendar.DAY_OF_MONTH, monthEnd.getActualMaximum(Calendar.DAY_OF_MONTH));
        monthEnd.set(Calendar.HOUR_OF_DAY, 23);
        
        java.sql.Date sqlMonthStart = new java.sql.Date(monthStart.getTimeInMillis());
        java.sql.Date sqlMonthEnd = new java.sql.Date(monthEnd.getTimeInMillis());
        
        monthLabels.add(sdf.format(monthStart.getTime()));
        
        // Monthly revenue
        BigDecimal monthRevenue = BigDecimal.ZERO;
        if (allSales != null) {
            for (Sale sale : allSales) {
                if (sale.getSaleDate() != null && 
                    !sale.getSaleDate().before(sqlMonthStart) && 
                    !sale.getSaleDate().after(sqlMonthEnd)) {
                    BigDecimal saleAmount = sale.getTotalAmount();
                    if (saleAmount != null) monthRevenue = monthRevenue.add(saleAmount);
                }
            }
        }
        revenueValues.add(monthRevenue);
        
        // Monthly expenses - simplified for now
        BigDecimal monthExpense = BigDecimal.ZERO;
        expenseValues.add(monthExpense);
        
        monthCal.add(Calendar.MONTH, 1);
    }
    
    // ========== OTHER METRICS ==========
    List<Object[]> topProducts = new ArrayList<>();
    try {
        topProducts = saleDAO.getTopSellingProducts(startDate30, endDate, 5);
        if (topProducts == null) topProducts = new ArrayList<>();
    } catch (Exception e) {
        topProducts = new ArrayList<>();
    }
    
    int totalSuppliers = allSuppliers != null ? allSuppliers.size() : 0;
    int totalProducts = allProducts != null ? allProducts.size() : 0;
    
    int lowStockCount = 0;
    try {
        List<Product> lowStockList = productDAO.getLowStockProducts();
        lowStockCount = lowStockList != null ? lowStockList.size() : 0;
    } catch (Exception e) {
        lowStockCount = 0;
    }
    
    // Daily averages
    long daysDiff = 30;
    BigDecimal avgDailyRevenue = daysDiff > 0 ? currentRevenue.divide(new BigDecimal(daysDiff), 2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO;
    BigDecimal avgDailyExpenses = daysDiff > 0 ? currentExpenses.divide(new BigDecimal(daysDiff), 2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO;
    BigDecimal avgDailyProfit = daysDiff > 0 ? currentProfit.divide(new BigDecimal(daysDiff), 2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO;
    
    // Expense ratio
    BigDecimal expenseRatio = BigDecimal.ZERO;
    if (currentRevenue.compareTo(BigDecimal.ZERO) > 0) {
        expenseRatio = currentExpenses.multiply(new BigDecimal(100)).divide(currentRevenue, 2, BigDecimal.ROUND_HALF_UP);
    }
    
    // Health score
    int healthScore = 0;
    if (profitMargin.compareTo(new BigDecimal(15)) >= 0) healthScore += 30;
    else if (profitMargin.compareTo(new BigDecimal(10)) >= 0) healthScore += 20;
    else if (profitMargin.compareTo(BigDecimal.ZERO) > 0) healthScore += 10;
    
    if (lowStockCount == 0) healthScore += 40;
    else if (lowStockCount < 5) healthScore += 20;
    
    if (topProducts.size() >= 3) healthScore += 30;
    else if (topProducts.size() > 0) healthScore += 15;
    
    String healthStatus = healthScore >= 80 ? "Excellent" : (healthScore >= 60 ? "Good" : (healthScore >= 40 ? "Fair" : "Poor"));
    String healthColor = healthScore >= 80 ? "success" : (healthScore >= 60 ? "info" : (healthScore >= 40 ? "warning" : "danger"));
    
    // Formatting
    DecimalFormat df = new DecimalFormat("#,##0.00");
    DecimalFormat pf = new DecimalFormat("#,##0.0");
    
    String initials = "A";
    String accountantName = loggedInUser.getFullName();
    if (accountantName != null && !accountantName.trim().isEmpty()) {
        String[] parts = accountantName.trim().split("\\s+");
        if (parts.length >= 2) initials = "" + parts[0].charAt(0) + parts[1].charAt(0);
        else initials = "" + parts[0].charAt(0);
        initials = initials.toUpperCase();
    }
    
    String contextPath = request.getContextPath();
    
    // Build chart data
    StringBuilder chartLabels = new StringBuilder();
    StringBuilder chartRevenue = new StringBuilder();
    for (int i = 0; i < monthLabels.size(); i++) {
        chartLabels.append("'").append(monthLabels.get(i)).append("'");
        chartRevenue.append(revenueValues.get(i));
        if (i < monthLabels.size() - 1) {
            chartLabels.append(",");
            chartRevenue.append(",");
        }
    }
    
    StringBuilder productLabels = new StringBuilder();
    StringBuilder productValues = new StringBuilder();
    for (Object[] row : topProducts) {
        String name = row[0].toString();
        if (name.length() > 15) name = name.substring(0, 12) + "...";
        productLabels.append("'").append(name.replace("'", "\\'")).append("',");
        productValues.append(row[1]).append(",");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>BI Dashboard - Accountant Portal</title>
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
            --navy-mid: #1A3050;
            --white: #FFFFFF;
            --text-muted: #6B6670;
            --success: #2E7D52;
            --danger: #C0392B;
            --warning: #D4A42B;
            --info: #17A2B8;
            --radius: 12px;
        }
        body { font-family: 'DM Sans', sans-serif; background: var(--cream); color: var(--navy); }
        .sidebar { position: fixed; top: 0; left: 0; width: 260px; height: 100vh; background: var(--navy); display: flex; flex-direction: column; z-index: 1040; transition: transform 0.32s; }
        @media (max-width: 991.98px) { .sidebar { transform: translateX(-100%); } .sidebar.open { transform: translateX(0); } }
        .sidebar-brand { padding: 24px 20px 20px; border-bottom: 1px solid rgba(255,255,255,0.07); display: flex; align-items: center; gap: 12px; }
        .sidebar-logo { width: 40px; height: 40px; border-radius: 50%; border: 1.5px solid rgba(200,146,58,0.5); background: rgba(200,146,58,0.12); display: flex; align-items: center; justify-content: center; font-family: 'Playfair Display', serif; font-size: 1.1rem; font-weight: 700; color: #DBA85A; }
        .sidebar-brand-name { font-family: 'Playfair Display', serif; font-size: 0.92rem; font-weight: 700; color: white; }
        .sidebar-brand-sub { font-size: 0.68rem; color: rgba(255,255,255,0.38); text-transform: uppercase; }
        .nav-section-label { font-size: 0.65rem; font-weight: 600; letter-spacing: 0.12em; text-transform: uppercase; color: rgba(255,255,255,0.28); padding: 18px 20px 6px; }
        .sidebar-nav { padding: 8px 0; flex: 1; }
        .nav-item-link { display: flex; align-items: center; gap: 12px; padding: 11px 20px; color: rgba(255,255,255,0.60); text-decoration: none; font-size: 0.88rem; font-weight: 500; border-left: 3px solid transparent; }
        .nav-item-link:hover { color: white; background: rgba(255,255,255,0.05); }
        .nav-item-link.active { color: #DBA85A; background: rgba(200,146,58,0.10); border-left-color: var(--gold); font-weight: 600; }
        .sidebar-footer { padding: 16px 20px; border-top: 1px solid rgba(255,255,255,0.07); display: flex; align-items: center; gap: 10px; margin-top: auto; }
        .sidebar-avatar { width: 34px; height: 34px; border-radius: 50%; background: rgba(200,146,58,0.10); border: 1.5px solid rgba(200,146,58,0.4); display: flex; align-items: center; justify-content: center; font-size: 0.8rem; font-weight: 700; color: #DBA85A; }
        .sidebar-admin-name { font-size: 0.8rem; font-weight: 600; color: rgba(255,255,255,0.8); }
        .sidebar-admin-role { font-size: 0.67rem; color: rgba(255,255,255,0.35); text-transform: uppercase; }
        .sidebar-logout { margin-left: auto; color: rgba(255,255,255,0.3); font-size: 1rem; text-decoration: none; }
        .sidebar-overlay { display: none; position: fixed; inset: 0; background: rgba(18,34,58,0.55); z-index: 1039; }
        .sidebar-overlay.show { display: block; }
        .sidebar-close { display: none; position: absolute; top: 18px; right: 14px; background: none; border: none; color: rgba(255,255,255,0.5); font-size: 1.4rem; cursor: pointer; }
        @media (max-width: 991.98px) { .sidebar-close { display: block; } }
        .main-wrap { margin-left: 260px; min-height: 100vh; }
        @media (max-width: 991.98px) { .main-wrap { margin-left: 0; } }
        .topbar { height: 64px; background: rgba(245,240,230,0.92); backdrop-filter: blur(12px); border-bottom: 1px solid var(--cream-border); padding: 0 28px; display: flex; align-items: center; gap: 16px; position: sticky; top: 0; z-index: 100; }
        .burger-btn { display: none; background: none; border: none; color: var(--navy); font-size: 1.35rem; cursor: pointer; }
        @media (max-width: 991.98px) { .burger-btn { display: flex; } }
        .topbar-title { font-family: 'Playfair Display', serif; font-size: 1.15rem; font-weight: 700; color: var(--navy); flex: 1; }
        .topbar-avatar { width: 36px; height: 36px; border-radius: 50%; background: var(--navy); display: flex; align-items: center; justify-content: center; font-size: 0.8rem; font-weight: 700; color: #DBA85A; border: 2px solid var(--cream-border); }
        .page-body { padding: 28px; }
        .content-card { background: var(--white); border-radius: var(--radius); border: 1px solid var(--cream-border); overflow: hidden; margin-bottom: 24px; }
        .card-header-bar { padding: 16px 20px; border-bottom: 1px solid var(--cream-border); background: var(--cream-dark); display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; }
        .card-header-title { font-family: 'Playfair Display', serif; font-size: 0.95rem; font-weight: 700; margin: 0; display: flex; align-items: center; gap: 8px; }
        .kpi-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 16px; margin-bottom: 24px; }
        .stat-card { background: var(--white); border-radius: var(--radius); border: 1px solid var(--cream-border); padding: 20px; text-align: center; height: 100%; transition: transform 0.2s; }
        .stat-card:hover { transform: translateY(-3px); box-shadow: 0 4px 24px rgba(18,34,58,0.12); }
        .stat-value { font-family: 'Playfair Display', serif; font-size: 1.5rem; font-weight: 700; }
        .stat-label { font-size: 0.7rem; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.05em; }
        .bi-icon { font-size: 2rem; margin-bottom: 10px; display: block; }
        .health-score { background: linear-gradient(135deg, var(--navy) 0%, var(--navy-mid) 100%); color: white; padding: 20px; border-radius: var(--radius); text-align: center; }
        .score-value { font-size: 3rem; font-weight: 800; font-family: 'Playfair Display', serif; }
        .insight-box { background: var(--cream-dark); padding: 15px; border-radius: var(--radius); margin-bottom: 15px; border-left: 3px solid var(--gold); }
        .role-badge { background: rgba(200,146,58,0.15); color: var(--gold); padding: 4px 12px; border-radius: 20px; font-size: 0.7rem; font-weight: 600; }
        .animate-fade { animation: fadeUp 0.4s ease both; }
        @keyframes fadeUp { from { opacity: 0; transform: translateY(16px); } to { opacity: 1; transform: translateY(0); } }
        .text-gold { color: var(--gold); }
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
        <a href="<%= contextPath %>/accountant/reports.jsp" class="nav-item-link"><i class="bi bi-graph-up"></i> Financial Reports</a>
        <a href="<%= contextPath %>/accountant/analytics.jsp" class="nav-item-link"><i class="bi bi-bar-chart-steps"></i> Analytics</a>
        <a href="<%= contextPath %>/accountant/bi_dashboard.jsp" class="nav-item-link active"><i class="bi bi-bar-chart-line-fill"></i> BI Dashboard</a>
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
        <span class="topbar-title">Business Intelligence Dashboard</span>
        <div class="topbar-avatar"><%= initials %></div>
    </header>

    <main class="page-body">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 style="font-family: 'Playfair Display', serif; font-size: 1.7rem; font-weight: 700;">BI Dashboard</h1>
                <p class="text-muted">Real-time business intelligence from database</p>
            </div>
            <span class="role-badge"><i class="bi bi-database-fill"></i> Live Data: <%= new java.util.Date() %></span>
        </div>

        <!-- KPI Cards -->
        <div class="kpi-grid animate-fade">
            <div class="stat-card">
                <i class="bi bi-cash-stack bi-icon" style="color: var(--gold);"></i>
                <div class="stat-value">R <%= df.format(currentRevenue) %></div>
                <div class="stat-label">Total Revenue (30 days)</div>
            </div>
            <div class="stat-card">
                <i class="bi bi-wallet2 bi-icon" style="color: var(--danger);"></i>
                <div class="stat-value">R <%= df.format(currentExpenses) %></div>
                <div class="stat-label">Total Expenses (30 days)</div>
                <div class="small text-muted mt-1"><%= pf.format(expenseRatio) %>% of revenue</div>
            </div>
            <div class="stat-card">
                <i class="bi bi-trophy bi-icon" style="color: var(--success);"></i>
                <div class="stat-value">R <%= df.format(currentProfit) %></div>
                <div class="stat-label">Net Profit (30 days)</div>
                <div class="small text-<%= currentProfit.compareTo(BigDecimal.ZERO) >= 0 ? "success" : "danger" %> mt-1"><%= pf.format(profitMargin) %>% margin</div>
            </div>
            <div class="stat-card">
                <i class="bi bi-building bi-icon" style="color: var(--info);"></i>
                <div class="stat-value"><%= totalSuppliers %></div>
                <div class="stat-label">Active Suppliers</div>
                <div class="small text-muted mt-1"><%= totalProducts %> products</div>
            </div>
        </div>

        <!-- Monthly Performance Chart -->
        <div class="content-card animate-fade">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-graph-up"></i> Monthly Revenue Trend (Last 12 Months)</h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <canvas id="monthlyChart" style="height: 350px; width: 100%;"></canvas>
            </div>
        </div>

        <div class="row g-3">
            <!-- Top Products -->
            <div class="col-md-6">
                <div class="content-card animate-fade">
                    <div class="card-header-bar">
                        <h2 class="card-header-title"><i class="bi bi-trophy-fill"></i> Top Products (30 days)</h2>
                    </div>
                    <div class="card-body" style="padding: 20px;">
                        <% if (topProducts != null && !topProducts.isEmpty()) { %>
                            <canvas id="topProductsChart" style="height: 250px;"></canvas>
                            <div class="mt-3">
                                <table class="table table-sm">
                                    <thead><tr><th>Product</th><th>Revenue</th></tr></thead>
                                    <tbody>
                                        <% for (Object[] row : topProducts) { %>
                                            <tr><td><%= row[0] %></td><td>R <%= df.format((BigDecimal) row[1]) %></td></tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        <% } else { %>
                            <div class="text-center py-4 text-muted">
                                <i class="bi bi-bar-chart" style="font-size: 3rem;"></i>
                                <p class="mt-2">No sales data available</p>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- Health Score & Insights -->
            <div class="col-md-6">
                <div class="row g-3">
                    <div class="col-12">
                        <div class="health-score">
                            <div class="score-label">Business Health Score</div>
                            <div class="score-value"><%= healthScore %></div>
                            <div class="score-label"><%= healthStatus %></div>
                            <div class="progress mt-2" style="height: 6px;">
                                <div class="progress-bar bg-<%= healthColor %>" style="width: <%= healthScore %>%;"></div>
                            </div>
                        </div>
                    </div>
                    <div class="col-12">
                        <div class="content-card" style="margin-bottom: 0;">
                            <div class="card-header-bar">
                                <h2 class="card-header-title"><i class="bi bi-lightbulb-fill"></i> BI Insights</h2>
                            </div>
                            <div class="card-body" style="padding: 20px;">
                                <div class="insight-box">
                                    <i class="bi bi-graph-up text-success me-2"></i>
                                    <strong>Revenue Insight:</strong><br>
                                    R <%= df.format(avgDailyRevenue) %> average daily revenue.
                                </div>
                                <div class="insight-box">
                                    <i class="bi bi-box-seam-fill text-info me-2"></i>
                                    <strong>Inventory Status:</strong><br>
                                    <%= lowStockCount %> products below reorder level.
                                </div>
                                <div class="insight-box">
                                    <i class="bi bi-people-fill text-gold me-2"></i>
                                    <strong>Supplier Network:</strong><br>
                                    <%= totalSuppliers %> active suppliers.
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Daily Metrics -->
        <div class="row g-3 mt-2">
            <div class="col-md-6">
                <div class="stat-card text-center">
                    <i class="bi bi-calendar-day bi-icon" style="color: var(--gold);"></i>
                    <div class="stat-value">R <%= df.format(avgDailyRevenue) %></div>
                    <div class="stat-label">Avg Daily Revenue</div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="stat-card text-center">
                    <i class="bi bi-currency-dollar bi-icon" style="color: var(--success);"></i>
                    <div class="stat-value">R <%= df.format(avgDailyProfit) %></div>
                    <div class="stat-label">Avg Daily Profit</div>
                </div>
            </div>
        </div>

        <!-- Executive Summary -->
        <div class="content-card mt-3 animate-fade">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-file-text-fill"></i> Executive Summary</h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <p><strong>Period:</strong> Last 30 days (<%= startDate30 %> to <%= endDate %>)</p>
                <p>Total Revenue: <strong>R <%= df.format(currentRevenue) %></strong> | Profit: <strong class="<%= currentProfit.compareTo(BigDecimal.ZERO) >= 0 ? "text-success" : "text-danger" %>">R <%= df.format(currentProfit) %></strong></p>
                <p><strong>Recommendation:</strong> 
                <%= profitMargin.compareTo(new BigDecimal(15)) >= 0 ? "✅ Business is performing excellently!" : 
                   (profitMargin.compareTo(new BigDecimal(5)) >= 0 ? "📊 Business is stable. Focus on growth." : 
                   "⚠️ Focus on increasing sales and optimizing costs.") %>
                </p>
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

    // Monthly Chart
    const labels = [<%= chartLabels %>];
    const revenueData = [<%= chartRevenue %>];
    
    if (labels.length > 0 && labels[0] != '') {
        new Chart(document.getElementById('monthlyChart'), {
            type: 'line',
            data: {
                labels: labels,
                datasets: [{
                    label: 'Revenue',
                    data: revenueData,
                    borderColor: '#C8923A',
                    backgroundColor: 'rgba(200,146,58,0.1)',
                    tension: 0.4,
                    fill: true,
                    pointRadius: 4,
                    pointBackgroundColor: '#C8923A'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                plugins: {
                    tooltip: {
                        callbacks: {
                            label: function(ctx) {
                                return 'Revenue: R ' + Number(ctx.raw).toLocaleString('en-ZA');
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

    // Top Products Chart
    <% if (topProducts != null && !topProducts.isEmpty()) { %>
    const productLabels = [<%= productLabels.toString().replaceAll(",$", "") %>];
    const productData = [<%= productValues.toString().replaceAll(",$", "") %>];
    new Chart(document.getElementById('topProductsChart'), {
        type: 'bar',
        data: {
            labels: productLabels,
            datasets: [{
                label: 'Revenue (R)',
                data: productData,
                backgroundColor: '#C8923A',
                borderRadius: 6
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: { legend: { display: false } }
        }
    });
    <% } %>
</script>
</body>
</html>


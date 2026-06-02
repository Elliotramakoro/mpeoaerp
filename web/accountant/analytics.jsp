<%-- web/accountant/analytics.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.SaleDAO, mpeoa.dao.ExpenseDAO, mpeoa.dao.ProductDAO, java.util.*, java.text.*, java.math.BigDecimal, java.sql.*" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Accountant".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    SaleDAO saleDAO = new SaleDAO();
    ExpenseDAO expenseDAO = new ExpenseDAO();
    ProductDAO productDAO = new ProductDAO();
    
    // Date ranges
    java.sql.Date endDate = new java.sql.Date(System.currentTimeMillis());
    Calendar cal = Calendar.getInstance();
    cal.add(Calendar.MONTH, -1);
    java.sql.Date startDate = new java.sql.Date(cal.getTimeInMillis());
    
    // Current period
    BigDecimal currentRevenue = saleDAO.getTotalSalesByDateRange(startDate, endDate);
    if (currentRevenue == null) currentRevenue = BigDecimal.ZERO;
    BigDecimal currentExpenses = expenseDAO.getTotalExpensesByDateRange(startDate, endDate);
    if (currentExpenses == null) currentExpenses = BigDecimal.ZERO;
    BigDecimal currentProfit = currentRevenue.subtract(currentExpenses);
    
    // Previous period
    Calendar prevCal = Calendar.getInstance();
    prevCal.setTime(startDate);
    prevCal.add(Calendar.MONTH, -1);
    java.sql.Date prevStartDate = new java.sql.Date(prevCal.getTimeInMillis());
    java.sql.Date prevEndDate = startDate;
    
    BigDecimal prevRevenue = saleDAO.getTotalSalesByDateRange(prevStartDate, prevEndDate);
    if (prevRevenue == null) prevRevenue = BigDecimal.ZERO;
    BigDecimal prevExpenses = expenseDAO.getTotalExpensesByDateRange(prevStartDate, prevEndDate);
    if (prevExpenses == null) prevExpenses = BigDecimal.ZERO;
    BigDecimal prevProfit = prevRevenue.subtract(prevExpenses);
    
    // Growth calculations
    double revenueGrowth = 0.0, expenseGrowth = 0.0, profitGrowth = 0.0;
    if (prevRevenue.compareTo(BigDecimal.ZERO) > 0) {
        revenueGrowth = currentRevenue.subtract(prevRevenue).divide(prevRevenue, 4, BigDecimal.ROUND_HALF_UP).multiply(new BigDecimal(100)).doubleValue();
    } else if (currentRevenue.compareTo(BigDecimal.ZERO) > 0) {
        revenueGrowth = 100.0;
    }
    if (prevExpenses.compareTo(BigDecimal.ZERO) > 0) {
        expenseGrowth = currentExpenses.subtract(prevExpenses).divide(prevExpenses, 4, BigDecimal.ROUND_HALF_UP).multiply(new BigDecimal(100)).doubleValue();
    } else if (currentExpenses.compareTo(BigDecimal.ZERO) > 0) {
        expenseGrowth = 100.0;
    }
    if (prevProfit.compareTo(BigDecimal.ZERO) > 0) {
        profitGrowth = currentProfit.subtract(prevProfit).divide(prevProfit, 4, BigDecimal.ROUND_HALF_UP).multiply(new BigDecimal(100)).doubleValue();
    } else if (currentProfit.compareTo(BigDecimal.ZERO) > 0) {
        profitGrowth = 100.0;
    }
    
    // Margins
    BigDecimal currentMargin = BigDecimal.ZERO;
    if (currentRevenue.compareTo(BigDecimal.ZERO) > 0) {
        currentMargin = currentProfit.divide(currentRevenue, 4, BigDecimal.ROUND_HALF_UP).multiply(new BigDecimal(100));
    }
    BigDecimal prevMargin = BigDecimal.ZERO;
    if (prevRevenue.compareTo(BigDecimal.ZERO) > 0) {
        prevMargin = prevProfit.divide(prevRevenue, 4, BigDecimal.ROUND_HALF_UP).multiply(new BigDecimal(100));
    }
    
    // Daily averages
    long daysDiff = Math.max((endDate.getTime() - startDate.getTime()) / 86400000L, 1);
    BigDecimal avgDailyRevenue = currentRevenue.divide(new BigDecimal(daysDiff), 2, BigDecimal.ROUND_HALF_UP);
    BigDecimal avgDailyExpenses = currentExpenses.divide(new BigDecimal(daysDiff), 2, BigDecimal.ROUND_HALF_UP);
    BigDecimal avgDailyProfit = currentProfit.divide(new BigDecimal(daysDiff), 2, BigDecimal.ROUND_HALF_UP);
    
    // Expense ratio
    BigDecimal expenseRatio = BigDecimal.ZERO;
    if (currentRevenue.compareTo(BigDecimal.ZERO) > 0) {
        expenseRatio = currentExpenses.divide(currentRevenue, 4, BigDecimal.ROUND_HALF_UP).multiply(new BigDecimal(100));
    }
    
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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Financial Analytics - Accountant Portal</title>
    
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet"/>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@600;700;800&family=DM+Sans:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
    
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
        .kpi-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-bottom: 24px; }
        .stat-card {
            background: var(--white); border-radius: var(--radius); border: 1px solid var(--cream-border);
            padding: 20px; text-align: center;
            height: 100%;
        }
        .stat-value { font-family: 'Playfair Display', serif; font-size: 1.5rem; font-weight: 700; }
        .growth-up { color: var(--success); }
        .growth-down { color: var(--danger); }
        .insight-box {
            background: var(--cream-dark);
            padding: 15px;
            border-radius: var(--radius);
            margin-bottom: 15px;
        }
        .progress-bar-custom {
            height: 8px;
            background: var(--cream-border);
            border-radius: 4px;
            overflow: hidden;
        }
        .progress-fill {
            height: 100%;
            border-radius: 4px;
            background: var(--gold);
        }
        .metric-value { font-size: 2rem; font-weight: 700; }
        .metric-label { font-size: 0.75rem; color: var(--text-muted); text-transform: uppercase; }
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
        <a href="<%= contextPath %>/accountant/analytics.jsp" class="nav-item-link active"><i class="bi bi-bar-chart-steps"></i> Analytics</a>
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
        <span class="topbar-title">Financial Analytics</span>
        <div class="topbar-avatar"><%= initials %></div>
    </header>

    <main class="page-body">
        <!-- KPI Grid -->
        <div class="kpi-grid">
            <div class="stat-card">
                <div class="stat-value">R <%= df.format(currentRevenue) %></div>
                <div class="stat-label">Revenue</div>
                <div class="<%= revenueGrowth >= 0 ? "growth-up" : "growth-down" %>">
                    <i class="bi bi-arrow-<%= revenueGrowth >= 0 ? "up" : "down" %>-short"></i>
                    <%= pf.format(Math.abs(revenueGrowth)) %>% vs last month
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-value" style="color: var(--danger);">R <%= df.format(currentExpenses) %></div>
                <div class="stat-label">Expenses</div>
                <div class="<%= expenseGrowth <= 0 ? "growth-up" : "growth-down" %>">
                    <i class="bi bi-arrow-<%= expenseGrowth <= 0 ? "down" : "up" %>-short"></i>
                    <%= pf.format(Math.abs(expenseGrowth)) %>% vs last month
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-value" style="color: var(--success);">R <%= df.format(currentProfit) %></div>
                <div class="stat-label">Profit</div>
                <div class="<%= profitGrowth >= 0 ? "growth-up" : "growth-down" %>">
                    <i class="bi bi-arrow-<%= profitGrowth >= 0 ? "up" : "down" %>-short"></i>
                    <%= pf.format(Math.abs(profitGrowth)) %>% vs last month
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-value"><%= pf.format(currentMargin) %>%</div>
                <div class="stat-label">Profit Margin</div>
                <div class="<%= currentMargin.compareTo(prevMargin) >= 0 ? "growth-up" : "growth-down" %>">
                    <i class="bi bi-arrow-<%= currentMargin.compareTo(prevMargin) >= 0 ? "up" : "down" %>-short"></i>
                    vs <%= pf.format(prevMargin) %>% last month
                </div>
            </div>
        </div>

        <!-- Key Ratios -->
        <div class="row g-3 mb-4">
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="metric-value"><%= pf.format(expenseRatio) %>%</div>
                    <div class="metric-label">Expense Ratio</div>
                    <div class="progress-bar-custom mt-2">
                        <div class="progress-fill" style="width: <%= Math.min(expenseRatio.doubleValue(), 100) %>%;"></div>
                    </div>
                    <div class="small text-muted mt-2">R <%= pf.format(expenseRatio) %> spent per R100 revenue</div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="metric-value">R <%= df.format(avgDailyRevenue) %></div>
                    <div class="metric-label">Avg Daily Revenue</div>
                    <div class="small text-muted">Over <%= daysDiff %> days</div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="metric-value" style="color: var(--success);">R <%= df.format(avgDailyProfit) %></div>
                    <div class="metric-label">Avg Daily Profit</div>
                    <div class="small text-muted">Net earnings per day</div>
                </div>
            </div>
        </div>

        <!-- Financial Health Score -->
        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-heart-pulse-fill"></i> Financial Health Score</h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <div class="row text-center">
                    <div class="col-md-3">
                        <div class="metric-value"><%= pf.format(currentMargin) %>%</div>
                        <div class="metric-label">Profitability</div>
                        <div class="small text-<%= currentMargin.compareTo(new BigDecimal(15)) >= 0 ? "success" : "warning" %>">
                            <%= currentMargin.compareTo(new BigDecimal(15)) >= 0 ? "Excellent" : "Needs Improvement" %>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="metric-value"><%= expenseRatio.compareTo(new BigDecimal(70)) < 0 ? "✓" : "⚠" %></div>
                        <div class="metric-label">Cost Control</div>
                        <div class="small text-<%= expenseRatio.compareTo(new BigDecimal(70)) < 0 ? "success" : "warning" %>">
                            <%= expenseRatio.compareTo(new BigDecimal(70)) < 0 ? "Good" : "High Expenses" %>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="metric-value"><%= revenueGrowth >= 0 ? "📈" : "📉" %></div>
                        <div class="metric-label">Growth Trend</div>
                        <div class="small text-<%= revenueGrowth >= 0 ? "success" : "danger" %>">
                            <%= revenueGrowth >= 0 ? "Growing" : "Declining" %>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="metric-value"><%= profitGrowth >= 0 ? "💰" : "⚠️" %></div>
                        <div class="metric-label">Profit Trend</div>
                        <div class="small text-<%= profitGrowth >= 0 ? "success" : "danger" %>">
                            <%= profitGrowth >= 0 ? "Improving" : "Declining" %>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Key Insights -->
        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-lightbulb-fill"></i> Key Insights & Recommendations</h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <div class="row">
                    <div class="col-md-6">
                        <div class="insight-box">
                            <i class="bi bi-graph-up text-success me-2"></i>
                            <strong>Revenue Analysis</strong><br>
                            <%= revenueGrowth >= 0 
                                ? "Revenue increased by " + pf.format(revenueGrowth) + "%. This indicates business growth."
                                : "Revenue decreased by " + pf.format(Math.abs(revenueGrowth)) + "%. Consider reviewing pricing or marketing strategies." %>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="insight-box">
                            <i class="bi bi-wallet2 text-danger me-2"></i>
                            <strong>Expense Analysis</strong><br>
                            <%= expenseGrowth <= 0 
                                ? "Expenses decreased by " + pf.format(Math.abs(expenseGrowth)) + "%. Good cost management!"
                                : "Expenses increased by " + pf.format(expenseGrowth) + "%. Review major expense categories for optimization." %>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="insight-box">
                            <i class="bi bi-calculator-fill text-info me-2"></i>
                            <strong>Profitability Analysis</strong><br>
                            <%= profitGrowth >= 0 
                                ? "Profit increased by " + pf.format(profitGrowth) + "%. Business is becoming more profitable."
                                : "Profit decreased by " + pf.format(Math.abs(profitGrowth)) + "%. Investigate revenue/expense factors." %>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="insight-box">
                            <i class="bi bi-pie-chart-fill text-warning me-2"></i>
                            <strong>Margin Analysis</strong><br>
                            <%= currentMargin.compareTo(new BigDecimal(15)) >= 0 
                                ? "Profit margin of " + pf.format(currentMargin) + "% is healthy. Maintain current strategies."
                                : "Profit margin is " + pf.format(currentMargin) + "%. Target at least 15% for sustainable growth." %>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Recommendations -->
        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-check-circle-fill"></i> Actionable Recommendations</h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <ul class="list-unstyled">
                    <% if (expenseRatio.compareTo(new BigDecimal(70)) > 0) { %>
                        <li class="mb-2"><i class="bi bi-arrow-right-circle-fill text-danger me-2"></i> <strong>Reduce Operating Costs:</strong> Your expense ratio is <%= pf.format(expenseRatio) %>%. Consider renegotiating supplier contracts or reducing discretionary spending.</li>
                    <% } %>
                    <% if (revenueGrowth < 0) { %>
                        <li class="mb-2"><i class="bi bi-arrow-right-circle-fill text-warning me-2"></i> <strong>Boost Revenue:</strong> Revenue declined by <%= pf.format(Math.abs(revenueGrowth)) %>%. Consider promotional campaigns or expanding product lines.</li>
                    <% } %>
                    <% if (currentMargin.compareTo(new BigDecimal(10)) < 0 && currentMargin.compareTo(BigDecimal.ZERO) > 0) { %>
                        <li class="mb-2"><i class="bi bi-arrow-right-circle-fill text-warning me-2"></i> <strong>Improve Margins:</strong> Current margin of <%= pf.format(currentMargin) %>% is below target. Review pricing strategy.</li>
                    <% } %>
                    <% if (currentMargin.compareTo(BigDecimal.ZERO) <= 0) { %>
                        <li class="mb-2"><i class="bi bi-arrow-right-circle-fill text-danger me-2"></i> <strong>Urgent Action Required:</strong> The business is operating at a loss. Immediate cost reduction measures needed.</li>
                    <% } %>
                    <% if (revenueGrowth >= 0 && expenseGrowth <= 0 && profitGrowth >= 0) { %>
                        <li class="mb-2"><i class="bi bi-arrow-right-circle-fill text-success me-2"></i> <strong>Excellent Performance:</strong> Revenue is up, expenses are down, and profit is growing. Maintain current strategies!</li>
                    <% } %>
                </ul>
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
</script>
</body>
</html>
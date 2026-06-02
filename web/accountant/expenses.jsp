<%-- web/accountant/expenses.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.ExpenseDAO, mpeoa.models.Expense, java.util.*, java.text.*, java.math.BigDecimal" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Accountant".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    ExpenseDAO expenseDAO = new ExpenseDAO();
    List<Expense> expenses = expenseDAO.getAllExpenses();
    
    String success = request.getParameter("success");
    String error = request.getParameter("error");
    
    DecimalFormat df = new DecimalFormat("#,##0.00");
    BigDecimal totalExpenses = BigDecimal.ZERO;
    if (expenses != null) {
        for (Expense e : expenses) {
            totalExpenses = totalExpenses.add(e.getAmount());
        }
    }
    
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
    <title>Expenses - Accountant Portal</title>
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
            --warning: #D4A42B;
            --danger: #C0392B;
            --radius: 12px;
        }
        body { font-family: 'DM Sans', sans-serif; background: var(--cream); color: var(--navy); }
        
        /* Sidebar styles */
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
        .btn-gold {
            background: var(--gold); color: white; border: none; border-radius: 8px;
            padding: 10px 20px; font-size: 0.85rem; font-weight: 600;
            text-decoration: none; display: inline-flex; align-items: center; gap: 8px;
        }
        .btn-gold:hover { background: #DBA85A; color: white; }
        .data-table { width: 100%; border-collapse: collapse; font-size: 0.8rem; }
        .data-table th { background: var(--cream); padding: 12px 16px; font-size: 0.7rem; font-weight: 600; text-transform: uppercase; border-bottom: 1px solid var(--cream-border); }
        .data-table td { padding: 12px 16px; border-bottom: 1px solid var(--cream-border); }
        .badge-pending { background: rgba(212,164,43,0.1); color: var(--warning); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; }
        .badge-approved { background: rgba(46,125,82,0.1); color: var(--success); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; }
        .empty-state { text-align: center; padding: 60px 20px; color: var(--text-muted); }
        .stat-card {
            background: var(--white); border-radius: var(--radius); border: 1px solid var(--cream-border);
            padding: 20px; text-align: center;
        }
        .stat-value { font-family: 'Playfair Display', serif; font-size: 1.5rem; font-weight: 700; }
        
        /* Form styles */
        .form-group { margin-bottom: 20px; }
        .form-label { display: block; font-size: 0.75rem; font-weight: 600; letter-spacing: 0.05em; text-transform: uppercase; color: var(--navy); margin-bottom: 7px; }
        .form-control, .form-select {
            width: 100%; padding: 10px 14px;
            border: 1.5px solid var(--cream-border); border-radius: 8px;
            font-family: var(--font-body); font-size: 0.88rem; color: var(--navy);
            background: var(--white); outline: none;
        }
        .form-control:focus, .form-select:focus {
            border-color: var(--gold); box-shadow: 0 0 0 3px var(--gold-pale);
        }
        .form-row {
            display: flex;
            gap: 20px;
            flex-wrap: wrap;
        }
        .form-row .form-group {
            flex: 1;
            min-width: 180px;
        }
        .alert-success {
            background: var(--success-pale);
            border: 1px solid rgba(46,125,82,0.25);
            color: var(--success);
            padding: 12px 16px;
            border-radius: var(--radius);
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .alert-danger {
            background: var(--danger-pale);
            border: 1px solid rgba(192,57,43,0.25);
            color: var(--danger);
            padding: 12px 16px;
            border-radius: var(--radius);
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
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
        <a href="<%= contextPath %>/accountant/expenses.jsp" class="nav-item-link active"><i class="bi bi-wallet2"></i> Expenses</a>
        <a href="<%= contextPath %>/accountant/sales.jsp" class="nav-item-link"><i class="bi bi-receipt"></i> Sales</a>
        <a href="<%= contextPath %>/accountant/suppliers.jsp" class="nav-item-link"><i class="bi bi-truck"></i> Suppliers</a>
        <div class="nav-section-label">Reports</div>
        <a href="<%= contextPath %>/accountant/reports.jsp" class="nav-item-link"><i class="bi bi-graph-up"></i> Financial Reports</a>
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
        <span class="topbar-title">Expense Management</span>
        <div class="topbar-avatar"><%= initials %></div>
    </header>

    <main class="page-body">
        <!-- Statistics -->
        <div class="row g-3 mb-4">
            <div class="col-md-6">
                <div class="stat-card">
                    <div class="stat-value">R <%= df.format(totalExpenses) %></div>
                    <div class="stat-label">Total Expenses</div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="stat-card">
                    <div class="stat-value"><%= expenses != null ? expenses.size() : 0 %></div>
                    <div class="stat-label">Total Records</div>
                </div>
            </div>
        </div>

        <!-- Success/Error Messages -->
        <% if (success != null) { %>
            <div class="alert-success">
                <i class="bi bi-check-circle-fill"></i> <%= success %>
            </div>
        <% } %>
        <% if (error != null) { %>
            <div class="alert-danger">
                <i class="bi bi-exclamation-triangle-fill"></i> <%= error %>
            </div>
        <% } %>

        <!-- Add Expense Form -->
        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-plus-circle-fill"></i> Record New Expense</h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <form action="<%= contextPath %>/accountant/manage-expense" method="post">
                    <input type="hidden" name="action" value="add">
                    <div class="form-row">
                        <div class="form-group">
                            <label class="form-label">Expense Category <span style="color: var(--danger);">*</span></label>
                            <select name="expenseCategory" class="form-select" required>
                                <option value="">Select Category</option>
                                <option value="Rent">Rent</option>
                                <option value="Salaries & Wages">Salaries & Wages</option>
                                <option value="Utilities">Utilities (Electricity, Water)</option>
                                <option value="Inventory Purchase">Inventory Purchase</option>
                                <option value="Marketing">Marketing & Advertising</option>
                                <option value="Maintenance">Maintenance & Repairs</option>
                                <option value="Transport">Transport & Logistics</option>
                                <option value="Supplies">Office Supplies</option>
                                <option value="Insurance">Insurance</option>
                                <option value="Taxes">Taxes & Licenses</option>
                                <option value="Other">Other Expenses</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Expense Date <span style="color: var(--danger);">*</span></label>
                            <input type="date" name="expenseDate" class="form-control" value="<%= new java.sql.Date(System.currentTimeMillis()) %>" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Amount (R) <span style="color: var(--danger);">*</span></label>
                            <input type="number" name="amount" class="form-control" step="0.01" min="0" placeholder="0.00" required>
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label class="form-label">Payment Method</label>
                            <select name="paymentMethod" class="form-select">
                                <option value="Cash">Cash</option>
                                <option value="Bank Transfer">Bank Transfer</option>
                                <option value="Cheque">Cheque</option>
                                <option value="Credit Card">Credit Card</option>
                                <option value="EFT">EFT</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Receipt Number</label>
                            <input type="text" name="receiptNumber" class="form-control" placeholder="Optional">
                        </div>
                        <div class="form-group">
                            <label class="form-label">&nbsp;</label>
                            <button type="submit" class="btn-gold" style="width: 100%;">
                                <i class="bi bi-check-lg"></i> Record Expense
                            </button>
                        </div>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Description</label>
                        <textarea name="description" class="form-control" rows="2" placeholder="Enter expense description..."></textarea>
                    </div>
                </form>
            </div>
        </div>

        <!-- Expenses List -->
        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-wallet2"></i> All Expenses</h2>
            </div>
            <div style="overflow-x: auto;">
                <% if (expenses != null && !expenses.isEmpty()) { %>
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Date</th>
                                <th>Category</th>
                                <th>Description</th>
                                <th>Amount</th>
                                <th>Payment Method</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Expense expense : expenses) { %>
                                <tr>
                                    <td><%= expense.getExpenseId() %></td>
                                    <td><%= expense.getExpenseDate() %></td>
                                    <td><%= expense.getExpenseCategory() %></td>
                                    <td><%= expense.getDescription() != null && expense.getDescription().length() > 40 ? expense.getDescription().substring(0, 40) + "..." : expense.getDescription() %></td>
                                    <td class="fw-bold">R <%= df.format(expense.getAmount()) %></td>
                                    <td><%= expense.getPaymentMethod() %></td>
                                    <td>
                                        <% if ("Approved".equalsIgnoreCase(expense.getStatus())) { %>
                                            <span class="badge-approved">Approved</span>
                                        <% } else { %>
                                            <span class="badge-pending">Pending</span>
                                        <% } %>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="empty-state">
                        <i class="bi bi-wallet2" style="font-size: 3rem;"></i>
                        <p class="mt-2">No expenses recorded.</p>
                    </div>
                <% } %>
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


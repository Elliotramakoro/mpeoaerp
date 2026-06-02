<%-- web/manager/inventory.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.ProductDAO, mpeoa.models.Product, java.util.*, java.text.*, java.math.BigDecimal" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Manager".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    ProductDAO productDAO = new ProductDAO();
    List<Product> products = productDAO.getAllProducts();
    List<Product> lowStockProducts = productDAO.getLowStockProducts();
    
    DecimalFormat df = new DecimalFormat("#,##0.00");
    int totalProducts = products != null ? products.size() : 0;
    int lowStockCount = lowStockProducts != null ? lowStockProducts.size() : 0;
    
    BigDecimal totalStockValue = BigDecimal.ZERO;
    if (products != null) {
        for (Product p : products) {
            totalStockValue = totalStockValue.add(p.getCostPrice().multiply(new BigDecimal(p.getStockQuantity())));
        }
    }
    
    String initials = "A";
    String managerName = loggedInUser.getFullName();
    if (managerName != null && !managerName.trim().isEmpty()) {
        String[] parts = managerName.trim().split("\\s+");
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
    <title>Inventory - Manager Portal</title>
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
        .badge-low { background: rgba(212,164,43,0.1); color: var(--warning); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; }
        .badge-out { background: rgba(192,57,43,0.1); color: var(--danger); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; }
        .badge-healthy { background: rgba(46,125,82,0.1); color: var(--success); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; }
        .stat-card {
            background: var(--white); border-radius: var(--radius); border: 1px solid var(--cream-border);
            padding: 20px; text-align: center;
        }
        .stat-value { font-family: 'Playfair Display', serif; font-size: 1.5rem; font-weight: 700; }
        .empty-state { text-align: center; padding: 60px 20px; color: var(--text-muted); }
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
            <div class="sidebar-brand-sub">Manager Portal</div>
        </div>
    </div>
    <nav class="sidebar-nav">
        <div class="nav-section-label">Main</div>
        <a href="<%= contextPath %>/manager/dashboard.jsp" class="nav-item-link"><i class="bi bi-grid-1x2-fill"></i> Dashboard</a>
        <div class="nav-section-label">Operations</div>
        <a href="<%= contextPath %>/manager/sales.jsp" class="nav-item-link"><i class="bi bi-receipt"></i> Sales</a>
        <a href="<%= contextPath %>/manager/expenses.jsp" class="nav-item-link"><i class="bi bi-wallet2"></i> Expenses</a>
        <a href="<%= contextPath %>/manager/inventory.jsp" class="nav-item-link active"><i class="bi bi-archive-fill"></i> Inventory</a>
        <a href="<%= contextPath %>/manager/suppliers.jsp" class="nav-item-link"><i class="bi bi-truck"></i> Suppliers</a>
        <div class="nav-section-label">Reports</div>
        <a href="<%= contextPath %>/manager/reports.jsp" class="nav-item-link"><i class="bi bi-graph-up"></i> Reports</a>
        <a href="<%= contextPath %>/manager/analytics.jsp" class="nav-item-link"><i class="bi bi-bar-chart-steps"></i> Analytics</a>
    </nav>
    <div class="sidebar-footer">
        <div class="sidebar-avatar"><%= initials %></div>
        <div>
            <div class="sidebar-admin-name"><%= managerName != null ? managerName : "Manager" %></div>
            <div class="sidebar-admin-role">Manager</div>
        </div>
        <a href="<%= contextPath %>/logout" class="sidebar-logout" title="Logout"><i class="bi bi-box-arrow-right"></i></a>
    </div>
</aside>

<div class="main-wrap">
    <header class="topbar">
        <button class="burger-btn" onclick="openSidebar()"><i class="bi bi-list"></i></button>
        <span class="topbar-title">Inventory Management</span>
        <div class="topbar-avatar"><%= initials %></div>
    </header>

    <main class="page-body">
        <div class="row g-3 mb-4">
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-value"><%= totalProducts %></div>
                    <div class="stat-label">Total Products</div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-value" style="color: var(--warning);"><%= lowStockCount %></div>
                    <div class="stat-label">Low Stock Items</div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-value">R <%= df.format(totalStockValue) %></div>
                    <div class="stat-label">Total Stock Value</div>
                </div>
            </div>
        </div>

        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-box-seam-fill"></i> Product Inventory</h2>
            </div>
            <div style="overflow-x: auto;">
                <% if (products != null && !products.isEmpty()) { %>
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Code</th>
                                <th>Product Name</th>
                                <th>Category</th>
                                <th>Unit Price</th>
                                <th>Cost Price</th>
                                <th>Stock</th>
                                <th>Reorder Level</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Product product : products) { 
                                String statusClass = "";
                                String statusText = "";
                                if (product.getStockQuantity() <= 0) {
                                    statusClass = "badge-out";
                                    statusText = "Out of Stock";
                                } else if (product.getStockQuantity() <= product.getReorderLevel()) {
                                    statusClass = "badge-low";
                                    statusText = "Low Stock";
                                } else {
                                    statusClass = "badge-healthy";
                                    statusText = "Healthy";
                                }
                            %>
                                <tr>
                                    <td><%= product.getProductCode() %></td>
                                    <td><%= product.getProductName() %></td>
                                    <td><%= product.getCategoryName() != null ? product.getCategoryName() : "-" %></td>
                                    <td>R <%= df.format(product.getUnitPrice()) %></td>
                                    <td>R <%= df.format(product.getCostPrice()) %></td>
                                    <td><strong><%= product.getStockQuantity() %></strong></td>
                                    <td><%= product.getReorderLevel() %></td>
                                    <td><span class="<%= statusClass %>"><%= statusText %></span></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="empty-state">
                        <i class="bi bi-box-seam" style="font-size: 3rem;"></i>
                        <p class="mt-2">No products found.</p>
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


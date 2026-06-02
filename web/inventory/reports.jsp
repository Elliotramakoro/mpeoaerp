<%-- web/inventory/reports.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.ProductDAO, mpeoa.dao.PurchaseDAO, mpeoa.models.Product, mpeoa.models.Purchase, java.util.*, java.text.*, java.math.BigDecimal" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Inventory Officer".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    ProductDAO productDAO = new ProductDAO();
    PurchaseDAO purchaseDAO = new PurchaseDAO();
    
    List<Product> products = null;
    List<Product> lowStockProducts = null;
    List<Purchase> purchases = null;
    
    try {
        products = productDAO.getAllProducts();
    } catch(Exception e) {
        products = new ArrayList<>();
    }
    
    try {
        lowStockProducts = productDAO.getLowStockProducts();
    } catch(Exception e) {
        lowStockProducts = new ArrayList<>();
    }
    
    try {
        purchases = purchaseDAO.getAllPurchases();
    } catch(Exception e) {
        purchases = new ArrayList<>();
    }
    
    // Calculate totals with null safety
    BigDecimal totalStockValue = BigDecimal.ZERO;
    int totalProducts = 0;
    int lowStockCount = 0;
    int outOfStockCount = 0;
    int healthyStockCount = 0;
    
    if (products != null) {
        totalProducts = products.size();
        for (Product product : products) {
            if (product != null) {
                BigDecimal costPrice = product.getCostPrice();
                int stockQty = product.getStockQuantity();
                if (costPrice != null) {
                    BigDecimal productValue = costPrice.multiply(new BigDecimal(stockQty));
                    totalStockValue = totalStockValue.add(productValue);
                }
                if (stockQty <= 0) {
                    outOfStockCount++;
                }
            }
        }
    }
    
    if (lowStockProducts != null) {
        lowStockCount = lowStockProducts.size();
    }
    
    healthyStockCount = totalProducts - lowStockCount - outOfStockCount;
    if (healthyStockCount < 0) healthyStockCount = 0;
    
    // Purchase stats
    BigDecimal totalPurchases = BigDecimal.ZERO;
    int pendingOrders = 0;
    if (purchases != null) {
        for (Purchase purchase : purchases) {
            if (purchase != null) {
                BigDecimal amount = purchase.getTotalAmount();
                if (amount != null) {
                    totalPurchases = totalPurchases.add(amount);
                }
                String paymentStatus = purchase.getPaymentStatus();
                if (paymentStatus != null && !"Paid".equalsIgnoreCase(paymentStatus)) {
                    pendingOrders++;
                }
            }
        }
    }
    
    DecimalFormat df = new DecimalFormat("#,##0.00");
    
    String initials = "IO";
    String officerName = loggedInUser.getFullName();
    if (officerName != null && !officerName.trim().isEmpty()) {
        String[] parts = officerName.trim().split("\\s+");
        if (parts.length >= 2) {
            initials = "" + parts[0].charAt(0) + parts[1].charAt(0);
        } else {
            initials = "" + parts[0].charAt(0);
        }
        initials = initials.toUpperCase();
    }
    
    String contextPath = request.getContextPath();
    
    // Create sorted list for top products
    List<Product> sortedProducts = new ArrayList<>();
    if (products != null) {
        for (Product p : products) {
            if (p != null) sortedProducts.add(p);
        }
        Collections.sort(sortedProducts, new Comparator<Product>() {
            public int compare(Product a, Product b) {
                if (a == null || b == null) return 0;
                BigDecimal valA = a.getCostPrice().multiply(new BigDecimal(a.getStockQuantity()));
                BigDecimal valB = b.getCostPrice().multiply(new BigDecimal(b.getStockQuantity()));
                return valB.compareTo(valA);
            }
        });
    }
    
    // Build pending purchases list
    List<Purchase> pendingPurchasesList = new ArrayList<>();
    if (purchases != null) {
        for (Purchase p : purchases) {
            if (p != null) {
                String status = p.getPaymentStatus();
                if (status != null && !"Paid".equalsIgnoreCase(status)) {
                    pendingPurchasesList.add(p);
                }
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inventory Reports - Inventory Portal</title>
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
        .stat-card { background: var(--white); border-radius: var(--radius); border: 1px solid var(--cream-border); padding: 20px; text-align: center; height: 100%; }
        .stat-value { font-family: 'Playfair Display', serif; font-size: 1.5rem; font-weight: 700; }
        .stat-label { font-size: 0.7rem; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.05em; }
        .data-table { width: 100%; border-collapse: collapse; font-size: 0.8rem; }
        .data-table th { background: var(--cream); padding: 12px 16px; font-size: 0.7rem; font-weight: 600; text-transform: uppercase; border-bottom: 1px solid var(--cream-border); }
        .data-table td { padding: 12px 16px; border-bottom: 1px solid var(--cream-border); }
        .btn-sm-outline { background: transparent; border: 1px solid var(--cream-border); color: var(--navy); padding: 5px 12px; border-radius: 6px; font-size: 0.7rem; font-weight: 600; text-decoration: none; }
        .badge-success { background: rgba(46,125,82,0.1); color: var(--success); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; display: inline-block; }
        .badge-warning { background: rgba(212,164,43,0.1); color: var(--warning); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; display: inline-block; }
        .badge-danger { background: rgba(192,57,43,0.1); color: var(--danger); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; display: inline-block; }
        .empty-state { text-align: center; padding: 60px 20px; color: var(--text-muted); }
        .mt-3 { margin-top: 16px; }
        .mt-4 { margin-top: 24px; }
        .mb-4 { margin-bottom: 24px; }
        .text-center { text-align: center; }
        .fw-bold { font-weight: 700; }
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
            <div class="sidebar-brand-sub">Inventory Portal</div>
        </div>
    </div>
    <nav class="sidebar-nav">
        <div class="nav-section-label">Main</div>
        <a href="<%= contextPath %>/inventory/dashboard.jsp" class="nav-item-link"><i class="bi bi-grid-1x2-fill"></i> Dashboard</a>
        <div class="nav-section-label">Management</div>
        <a href="<%= contextPath %>/inventory/products.jsp" class="nav-item-link"><i class="bi bi-box-seam-fill"></i> Products</a>
        <a href="<%= contextPath %>/inventory/stock.jsp" class="nav-item-link"><i class="bi bi-archive-fill"></i> Stock Management</a>
        <a href="<%= contextPath %>/inventory/suppliers.jsp" class="nav-item-link"><i class="bi bi-truck"></i> Suppliers</a>
        <a href="<%= contextPath %>/inventory/purchases.jsp" class="nav-item-link"><i class="bi bi-cart-fill"></i> Purchase Orders</a>
        <div class="nav-section-label">Reports</div>
        <a href="<%= contextPath %>/inventory/reports.jsp" class="nav-item-link active"><i class="bi bi-graph-up"></i> Inventory Reports</a>
    </nav>
    <div class="sidebar-footer">
        <div class="sidebar-avatar"><%= initials %></div>
        <div>
            <div class="sidebar-admin-name"><%= officerName != null ? officerName : "Inventory Officer" %></div>
            <div class="sidebar-admin-role">Inventory Officer</div>
        </div>
        <a href="<%= contextPath %>/logout" class="sidebar-logout" title="Logout"><i class="bi bi-box-arrow-right"></i></a>
    </div>
</aside>

<div class="main-wrap">
    <header class="topbar">
        <button class="burger-btn" onclick="openSidebar()"><i class="bi bi-list"></i></button>
        <span class="topbar-title">Inventory Reports</span>
        <div class="topbar-avatar"><%= initials %></div>
    </header>

    <main class="page-body">
        <div class="mb-4">
            <h1 style="font-family: 'Playfair Display', serif; font-size: 1.7rem; font-weight: 700;">Inventory Reports</h1>
            <p class="text-muted">Stock analysis and inventory insights</p>
        </div>

        <!-- Summary Stats -->
        <div class="row g-3 mb-4">
            <div class="col-md-3 col-6">
                <div class="stat-card">
                    <div class="stat-value"><%= totalProducts %></div>
                    <div class="stat-label">Total Products</div>
                </div>
            </div>
            <div class="col-md-3 col-6">
                <div class="stat-card">
                    <div class="stat-value">R <%= df.format(totalStockValue) %></div>
                    <div class="stat-label">Total Stock Value</div>
                </div>
            </div>
            <div class="col-md-3 col-6">
                <div class="stat-card">
                    <div class="stat-value"><%= lowStockCount + outOfStockCount %></div>
                    <div class="stat-label">Needs Attention</div>
                </div>
            </div>
            <div class="col-md-3 col-6">
                <div class="stat-card">
                    <div class="stat-value">R <%= df.format(totalPurchases) %></div>
                    <div class="stat-label">Total Purchases</div>
                </div>
            </div>
        </div>

        <div class="row g-3">
            <!-- Stock Health Chart -->
            <div class="col-md-6">
                <div class="content-card">
                    <div class="card-header-bar">
                        <h2 class="card-header-title"><i class="bi bi-heart-pulse-fill"></i> Stock Health</h2>
                    </div>
                    <div style="padding: 20px;">
                        <canvas id="healthChart" style="height: 250px;"></canvas>
                        <div class="mt-3 text-center">
                            <span class="badge-success">Healthy: <%= healthyStockCount %></span>
                            <span class="badge-warning" style="margin-left: 10px;">Low Stock: <%= lowStockCount %></span>
                            <span class="badge-danger" style="margin-left: 10px;">Out of Stock: <%= outOfStockCount %></span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Top Products by Value -->
            <div class="col-md-6">
                <div class="content-card">
                    <div class="card-header-bar">
                        <h2 class="card-header-title"><i class="bi bi-piggy-bank-fill"></i> Highest Stock Value</h2>
                    </div>
                    <div style="overflow-x: auto;">
                        <% if (sortedProducts != null && !sortedProducts.isEmpty()) { %>
                            <table class="data-table">
                                <thead>
                                    <tr><th>Product</th><th>Stock</th><th>Unit Price</th><th>Total Value</th></tr>
                                </thead>
                                <tbody>
                                    <% 
                                    int maxDisplay = Math.min(5, sortedProducts.size());
                                    for (int i = 0; i < maxDisplay; i++) { 
                                        Product p = sortedProducts.get(i);
                                        if (p != null) {
                                            BigDecimal value = p.getCostPrice().multiply(new BigDecimal(p.getStockQuantity()));
                                    %>
                                        <tr>
                                            <td><%= p.getProductName() != null ? p.getProductName() : "-" %></td>
                                            <td><%= p.getStockQuantity() %> units</td>
                                            <td>R <%= df.format(p.getCostPrice()) %></td>
                                            <td class="fw-bold">R <%= df.format(value) %></td>
                                        </tr>
                                    <% } } %>
                                </tbody>
                            </table>
                        <% } else { %>
                            <div class="empty-state"><p>No product data available</p></div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>

        <!-- Low Stock Report -->
        <div class="content-card mt-3">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-exclamation-triangle-fill"></i> Low Stock Report</h2>
            </div>
            <div style="overflow-x: auto;">
                <% if (lowStockProducts != null && !lowStockProducts.isEmpty()) { %>
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Product Code</th>
                                <th>Product Name</th>
                                <th>Current Stock</th>
                                <th>Reorder Level</th>
                                <th>Shortage</th>
                                <th>Recommended Order</th>
                            </thead>
                        <tbody>
                            <% for (Product product : lowStockProducts) { 
                                if (product != null) {
                                    int shortage = product.getReorderLevel() - product.getStockQuantity();
                                    if (shortage < 0) shortage = 0;
                                    int recommended = product.getReorderLevel() * 2 - product.getStockQuantity();
                                    if (recommended < product.getReorderLevel()) recommended = product.getReorderLevel();
                            %>
                                <tr>
                                    <td><%= product.getProductCode() != null ? product.getProductCode() : "-" %></td>
                                    <td><%= product.getProductName() != null ? product.getProductName() : "-" %></td>
                                    <td class="fw-bold text-warning"><%= product.getStockQuantity() %></td>
                                    <td><%= product.getReorderLevel() %></td>
                                    <td><%= shortage %></td>
                                    <td><%= recommended %></td>
                                </tr>
                            <% } } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="empty-state">
                        <i class="bi bi-check-circle-fill text-success" style="font-size: 3rem;"></i>
                        <p>All stock levels are healthy!</p>
                    </div>
                <% } %>
            </div>
        </div>

        <!-- Pending Orders Report -->
        <div class="content-card mt-3">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-clock-fill"></i> Pending Purchase Orders</h2>
            </div>
            <div style="overflow-x: auto;">
                <% if (pendingPurchasesList != null && !pendingPurchasesList.isEmpty()) { %>
                    <table class="data-table">
                        <thead>
                            <tr><th>PO Number</th><th>Date</th><th>Supplier</th><th>Amount</th><th>Status</th></tr>
                        </thead>
                        <tbody>
                            <% for (Purchase purchase : pendingPurchasesList) { 
                                if (purchase != null) {
                            %>
                                <tr>
                                    <td><%= purchase.getPurchaseOrderNumber() != null ? purchase.getPurchaseOrderNumber() : "-" %></td>
                                    <td><%= purchase.getPurchaseDate() != null ? purchase.getPurchaseDate() : "-" %></td>
                                    <td><%= purchase.getSupplierName() != null ? purchase.getSupplierName() : "-" %></td>
                                    <td>R <%= df.format(purchase.getTotalAmount()) %></td>
                                    <td><span class="badge-warning">Pending</span></td>
                                </tr>
                            <% } } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="empty-state">
                        <i class="bi bi-check-circle-fill text-success" style="font-size: 3rem;"></i>
                        <p>No pending purchase orders!</p>
                    </div>
                <% } %>
            </div>
        </div>

        <!-- Export Button -->
        <div class="text-end mt-3">
            <button class="btn-sm-outline" onclick="window.print()">
                <i class="bi bi-printer-fill"></i> Print Report
            </button>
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
    
    // Health Chart
    var ctx = document.getElementById('healthChart');
    if (ctx) {
        new Chart(ctx, {
            type: 'doughnut',
            data: { 
                labels: ['Healthy Stock', 'Low Stock', 'Out of Stock'], 
                datasets: [{ 
                    data: [<%= healthyStockCount %>, <%= lowStockCount %>, <%= outOfStockCount %>], 
                    backgroundColor: ['#2E7D52', '#D4A42B', '#C0392B'] 
                }] 
            },
            options: { responsive: true, maintainAspectRatio: true }
        });
    }
</script>
</body>
</html>


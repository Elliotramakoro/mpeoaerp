<%-- web/inventory/purchase-detail.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.models.Purchase, mpeoa.models.PurchaseItem, java.util.*, java.text.*" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Inventory Officer".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    Purchase purchase = (Purchase) request.getAttribute("purchase");
    List<PurchaseItem> items = (List<PurchaseItem>) request.getAttribute("items");
    
    if (purchase == null) {
        response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Purchase order not found");
        return;
    }
    
    DecimalFormat df = new DecimalFormat("#,##0.00");
    
    String initials = "IO";
    String officerName = loggedInUser.getFullName();
    if (officerName != null && !officerName.trim().isEmpty()) {
        String[] parts = officerName.trim().split("\\s+");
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
    <title>Purchase Order Details - Inventory Portal</title>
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
        .btn-gold { background: var(--gold); color: white; border: none; border-radius: 8px; padding: 10px 20px; font-size: 0.85rem; font-weight: 600; text-decoration: none; display: inline-flex; align-items: center; gap: 8px; }
        .btn-sm-outline { background: transparent; border: 1px solid var(--cream-border); color: var(--navy); padding: 5px 12px; border-radius: 6px; font-size: 0.7rem; font-weight: 600; text-decoration: none; }
        .data-table { width: 100%; border-collapse: collapse; font-size: 0.8rem; }
        .data-table th { background: var(--cream); padding: 12px 16px; font-size: 0.7rem; font-weight: 600; text-transform: uppercase; border-bottom: 1px solid var(--cream-border); }
        .data-table td { padding: 12px 16px; border-bottom: 1px solid var(--cream-border); }
        .badge-success { background: rgba(46,125,82,0.1); color: var(--success); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; }
        .badge-warning { background: rgba(212,164,43,0.1); color: #D4A42B; padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; }
        .info-row { display: flex; padding: 10px 0; border-bottom: 1px solid var(--cream-border); }
        .info-label { width: 150px; font-weight: 600; color: var(--text-muted); }
        .info-value { flex: 1; }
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
        <a href="<%= contextPath %>/inventory/purchases.jsp" class="nav-item-link active"><i class="bi bi-cart-fill"></i> Purchase Orders</a>
        <div class="nav-section-label">Reports</div>
        <a href="<%= contextPath %>/inventory/reports.jsp" class="nav-item-link"><i class="bi bi-graph-up"></i> Inventory Reports</a>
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
        <span class="topbar-title">Purchase Order Details</span>
        <div class="topbar-avatar"><%= initials %></div>
    </header>

    <main class="page-body">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 style="font-family: 'Playfair Display', serif; font-size: 1.7rem; font-weight: 700;">Purchase Order</h1>
                <p class="text-muted"><%= purchase.getPurchaseOrderNumber() %></p>
            </div>
            <a href="<%= contextPath %>/inventory/purchases.jsp" class="btn-sm-outline">
                <i class="bi bi-arrow-left"></i> Back to Orders
            </a>
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="content-card">
                    <div class="card-header-bar">
                        <h2 class="card-header-title"><i class="bi bi-info-circle-fill"></i> Order Information</h2>
                    </div>
                    <div style="padding: 20px;">
                        <div class="info-row">
                            <div class="info-label">PO Number:</div>
                            <div class="info-value"><strong><%= purchase.getPurchaseOrderNumber() %></strong></div>
                        </div>
                        <div class="info-row">
                            <div class="info-label">Purchase Date:</div>
                            <div class="info-value"><%= purchase.getPurchaseDate() %></div>
                        </div>
                        <div class="info-row">
                            <div class="info-label">Supplier:</div>
                            <div class="info-value"><%= purchase.getSupplierName() != null ? purchase.getSupplierName() : "-" %></div>
                        </div>
                        <div class="info-row">
                            <div class="info-label">Payment Status:</div>
                            <div class="info-value">
                                <% if ("Paid".equalsIgnoreCase(purchase.getPaymentStatus())) { %>
                                    <span class="badge-success">Paid</span>
                                <% } else { %>
                                    <span class="badge-warning">Pending</span>
                                <% } %>
                            </div>
                        </div>
                        <div class="info-row">
                            <div class="info-label">Total Amount:</div>
                            <div class="info-value"><strong>R <%= df.format(purchase.getTotalAmount()) %></strong></div>
                        </div>
                        <% if (purchase.getNotes() != null && !purchase.getNotes().isEmpty()) { %>
                        <div class="info-row">
                            <div class="info-label">Notes:</div>
                            <div class="info-value"><%= purchase.getNotes() %></div>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>
            
            <div class="col-md-6">
                <div class="content-card">
                    <div class="card-header-bar">
                        <h2 class="card-header-title"><i class="bi bi-box-seam-fill"></i> Order Items</h2>
                    </div>
                    <div style="overflow-x: auto;">
                        <% if (items != null && !items.isEmpty()) { %>
                            <table class="data-table">
                                <thead>
                                    <tr><th>Product</th><th>Quantity</th><th>Unit Price</th><th>Total</th></tr>
                                </thead>
                                <tbody>
                                    <% for (PurchaseItem item : items) { %>
                                        <tr>
                                            <td><%= item.getProductName() != null ? item.getProductName() : "Product ID: " + item.getProductId() %></td>
                                            <td><%= item.getQuantity() %></td>
                                            <td>R <%= df.format(item.getUnitPrice()) %></td>
                                            <td class="fw-bold">R <%= df.format(item.getTotalPrice()) %></td>
                                        </tr>
                                    <% } %>
                                </tbody>
                                <tfoot>
                                    <tr><td colspan="3" class="fw-bold text-end">Grand Total:</td>
                                        <td class="fw-bold">R <%= df.format(purchase.getTotalAmount()) %></td>
                                    </tr>
                                </tfoot>
                            </table>
                        <% } else { %>
                            <div class="empty-state"><p>No items found</p></div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="text-end mt-3">
            <% if (!"Paid".equalsIgnoreCase(purchase.getPaymentStatus())) { %>
                <a href="<%= contextPath %>/inventory/purchase-pay?id=<%= purchase.getPurchaseId() %>" class="btn-gold" onclick="return confirm('Mark this purchase order as paid?')">
                    <i class="bi bi-credit-card-fill"></i> Mark as Paid
                </a>
            <% } %>
            <button class="btn-sm-outline ms-2" onclick="window.print()">
                <i class="bi bi-printer-fill"></i> Print
            </button>
        </div>
    </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function openSidebar() { document.getElementById('sidebar').classList.add('open'); document.getElementById('sidebarOverlay').classList.add('show'); document.body.style.overflow = 'hidden'; }
    function closeSidebar() { document.getElementById('sidebar').classList.remove('open'); document.getElementById('sidebarOverlay').classList.remove('show'); document.body.style.overflow = ''; }
</script>
</body>
</html>


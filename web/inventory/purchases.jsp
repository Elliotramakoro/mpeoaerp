<%-- web/inventory/purchases.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.PurchaseDAO, mpeoa.dao.SupplierDAO, mpeoa.dao.ProductDAO, mpeoa.models.Purchase, mpeoa.models.Supplier, mpeoa.models.Product, java.util.*, java.text.*, java.math.BigDecimal" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Inventory Officer".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    PurchaseDAO purchaseDAO = new PurchaseDAO();
    SupplierDAO supplierDAO = new SupplierDAO();
    ProductDAO productDAO = new ProductDAO();
    
    List<Purchase> purchases = purchaseDAO.getAllPurchases();
    List<Supplier> suppliers = supplierDAO.getAllSuppliers();
    List<Product> products = productDAO.getAllProducts();
    List<Purchase> pendingPurchases = purchaseDAO.getPendingPurchases();
    
    String success = request.getParameter("success");
    String error = request.getParameter("error");
    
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
    
    // Calculate counts for pending orders (based on payment status)
    int actualPendingCount = 0;
    if (pendingPurchases != null) {
        actualPendingCount = pendingPurchases.size();
    } else if (purchases != null) {
        for (Purchase p : purchases) {
            if (p.getPaymentStatus() != null && !"Paid".equalsIgnoreCase(p.getPaymentStatus())) {
                actualPendingCount++;
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Purchase Orders - Inventory Portal</title>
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
        .btn-gold:hover { background: #DBA85A; color: white; }
        .btn-sm-outline { background: transparent; border: 1px solid var(--cream-border); color: var(--navy); padding: 5px 12px; border-radius: 6px; font-size: 0.7rem; font-weight: 600; text-decoration: none; }
        .btn-sm-outline:hover { border-color: var(--gold); background: rgba(200,146,58,0.10); color: var(--gold); }
        .data-table { width: 100%; border-collapse: collapse; font-size: 0.8rem; }
        .data-table th { background: var(--cream); padding: 12px 16px; font-size: 0.7rem; font-weight: 600; text-transform: uppercase; border-bottom: 1px solid var(--cream-border); }
        .data-table td { padding: 12px 16px; border-bottom: 1px solid var(--cream-border); }
        .form-group { margin-bottom: 20px; }
        .form-label { display: block; font-size: 0.75rem; font-weight: 600; letter-spacing: 0.05em; text-transform: uppercase; color: var(--navy); margin-bottom: 7px; }
        .form-control, .form-select { width: 100%; padding: 10px 14px; border: 1.5px solid var(--cream-border); border-radius: 8px; font-size: 0.88rem; background: var(--white); }
        .badge-success { background: rgba(46,125,82,0.1); color: var(--success); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; }
        .badge-warning { background: rgba(212,164,43,0.1); color: var(--warning); padding: 4px 8px; border-radius: 12px; font-size: 0.65rem; }
        .alert-warning { background: rgba(212,164,43,0.1); border: 1px solid rgba(212,164,43,0.25); color: var(--warning); padding: 12px 16px; border-radius: var(--radius); margin-bottom: 20px; display: flex; align-items: center; gap: 10px; }
        .alert-success { background: rgba(46,125,82,0.1); border: 1px solid rgba(46,125,82,0.25); color: var(--success); padding: 12px 16px; border-radius: var(--radius); margin-bottom: 20px; display: flex; align-items: center; gap: 10px; }
        .alert-danger { background: rgba(192,57,43,0.1); border: 1px solid rgba(192,57,43,0.25); color: var(--danger); padding: 12px 16px; border-radius: var(--radius); margin-bottom: 20px; display: flex; align-items: center; gap: 10px; }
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
        <span class="topbar-title">Purchase Orders</span>
        <div class="topbar-avatar"><%= initials %></div>
    </header>

    <main class="page-body">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 style="font-family: 'Playfair Display', serif; font-size: 1.7rem; font-weight: 700;">Purchase Orders</h1>
                <p class="text-muted">Create and manage supplier purchase orders</p>
            </div>
            <button class="btn-gold" data-bs-toggle="modal" data-bs-target="#addPurchaseModal">
                <i class="bi bi-plus-circle-fill"></i> Create Purchase Order
            </button>
        </div>

        <% if (success != null) { %>
            <div class="alert-success"><i class="bi bi-check-circle-fill"></i> <%= success %></div>
        <% } %>
        <% if (error != null) { %>
            <div class="alert-danger"><i class="bi bi-exclamation-triangle-fill"></i> <%= error %></div>
        <% } %>

        <!-- Pending Orders Alert (based on payment status) -->
        <% if (actualPendingCount > 0) { %>
            <div class="alert-warning">
                <i class="bi bi-clock-fill"></i>
                <span>You have <strong><%= actualPendingCount %></strong> pending purchase order(s) awaiting payment.</span>
            </div>
        <% } %>

        <!-- All Purchase Orders -->
        <div class="content-card">
            <div class="card-header-bar">
                <h2 class="card-header-title"><i class="bi bi-cart-fill"></i> All Purchase Orders</h2>
                <input type="text" id="searchInput" class="form-control" style="width: 200px;" placeholder="Search PO...">
            </div>
            <div style="overflow-x: auto;">
                <% if (purchases != null && !purchases.isEmpty()) { %>
                    <table class="data-table" id="purchaseTable">
                        <thead>
                            <tr>
                                <th>PO Number</th>
                                <th>Date</th>
                                <th>Supplier</th>
                                <th>Total Amount</th>
                                <th>Payment Status</th>
                                <th>Actions</th>
                            </thead>
                        <tbody>
                            <% for (Purchase purchase : purchases) { 
                                String paymentStatus = purchase.getPaymentStatus();
                            %>
                                <tr>
                                    <td><strong><%= purchase.getPurchaseOrderNumber() %></strong></td>
                                    <td><%= purchase.getPurchaseDate() != null ? purchase.getPurchaseDate() : "-" %></td>
                                    <td><%= purchase.getSupplierName() != null ? purchase.getSupplierName() : "-" %></td>
                                    <td class="fw-bold">R <%= df.format(purchase.getTotalAmount()) %></td>
                                    <td>
                                        <% if ("Paid".equalsIgnoreCase(paymentStatus)) { %>
                                            <span class="badge-success"><i class="bi bi-check-circle-fill"></i> Paid</span>
                                        <% } else if ("Pending".equalsIgnoreCase(paymentStatus)) { %>
                                            <span class="badge-warning"><i class="bi bi-clock-fill"></i> Pending</span>
                                        <% } else { %>
                                            <span class="badge-warning"><%= paymentStatus != null ? paymentStatus : "Pending" %></span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <a href="<%= contextPath %>/inventory/purchase-view?id=<%= purchase.getPurchaseId() %>" class="btn-sm-outline">
                                            <i class="bi bi-eye-fill"></i> View
                                        </a>
                                        <% if (!"Paid".equalsIgnoreCase(paymentStatus)) { %>
                                            <a href="<%= contextPath %>/inventory/purchase-pay?id=<%= purchase.getPurchaseId() %>" class="btn-sm-outline" style="margin-left: 5px;">
                                                <i class="bi bi-credit-card-fill"></i> Mark Paid
                                            </a>
                                        <% } %>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="empty-state">
                        <i class="bi bi-cart" style="font-size: 3rem;"></i>
                        <p>No purchase orders yet.</p>
                        <button class="btn-gold mt-2" data-bs-toggle="modal" data-bs-target="#addPurchaseModal">
                            <i class="bi bi-plus-circle-fill"></i> Create First Order
                        </button>
                    </div>
                <% } %>
            </div>
        </div>
    </main>
</div>

<!-- Create Purchase Order Modal -->
<div class="modal fade" id="addPurchaseModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Create Purchase Order</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form action="<%= contextPath %>/inventory/purchase-create" method="post">
                <div class="modal-body">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">Supplier *</label>
                                <select name="supplierId" class="form-select" required>
                                    <option value="">Select Supplier</option>
                                    <% for (Supplier supplier : suppliers) { %>
                                        <option value="<%= supplier.getSupplierId() %>"><%= supplier.getSupplierName() %></option>
                                    <% } %>
                                </select>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group">
                                <label class="form-label">Purchase Date</label>
                                <input type="date" name="purchaseDate" class="form-control" value="<%= new java.sql.Date(System.currentTimeMillis()) %>">
                            </div>
                        </div>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Order Notes</label>
                        <textarea name="notes" class="form-control" rows="2" placeholder="Special instructions, delivery notes, etc."></textarea>
                    </div>
                    <hr>
                    <h6>Order Items</h6>
                    <div id="orderItems">
                        <div class="row mb-2 item-row">
                            <div class="col-md-6">
                                <select name="productId[]" class="form-select" required>
                                    <option value="">Select Product</option>
                                    <% for (Product product : products) { %>
                                        <option value="<%= product.getProductId() %>"><%= product.getProductName() %> (Stock: <%= product.getStockQuantity() %>)</option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="col-md-3">
                                <input type="number" name="quantity[]" class="form-control" placeholder="Quantity" required>
                            </div>
                            <div class="col-md-3">
                                <input type="number" name="unitPrice[]" class="form-control" step="0.01" placeholder="Unit Price (R)" required>
                            </div>
                            <div class="col-md-2">
                                <button type="button" class="btn-sm-outline remove-item">Remove</button>
                            </div>
                        </div>
                    </div>
                    <button type="button" class="btn-sm-outline" id="addItemBtn">+ Add Another Item</button>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-sm-outline" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn-gold">Create Purchase Order</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function openSidebar() { document.getElementById('sidebar').classList.add('open'); document.getElementById('sidebarOverlay').classList.add('show'); document.body.style.overflow = 'hidden'; }
    function closeSidebar() { document.getElementById('sidebar').classList.remove('open'); document.getElementById('sidebarOverlay').classList.remove('show'); document.body.style.overflow = ''; }
    
    document.getElementById('searchInput').addEventListener('keyup', function() {
        let filter = this.value.toLowerCase();
        let rows = document.querySelectorAll('#purchaseTable tbody tr');
        rows.forEach(row => {
            let text = row.textContent.toLowerCase();
            row.style.display = text.includes(filter) ? '' : 'none';
        });
    });
    
    // Dynamic form for order items
    document.getElementById('addItemBtn').addEventListener('click', function() {
        let container = document.getElementById('orderItems');
        let newRow = document.createElement('div');
        newRow.className = 'row mb-2 item-row';
        newRow.innerHTML = `
            <div class="col-md-6">
                <select name="productId[]" class="form-select" required>
                    <option value="">Select Product</option>
                    <% for (Product product : products) { %>
                        <option value="<%= product.getProductId() %>"><%= product.getProductName() %></option>
                    <% } %>
                </select>
            </div>
            <div class="col-md-3">
                <input type="number" name="quantity[]" class="form-control" placeholder="Quantity" required>
            </div>
            <div class="col-md-3">
                <input type="number" name="unitPrice[]" class="form-control" step="0.01" placeholder="Unit Price (R)" required>
            </div>
            <div class="col-md-2">
                <button type="button" class="btn-sm-outline remove-item">Remove</button>
            </div>
        `;
        container.appendChild(newRow);
    });
    
    document.addEventListener('click', function(e) {
        if (e.target.classList.contains('remove-item')) {
            e.target.closest('.item-row').remove();
        }
    });
</script>
</body>
</html>


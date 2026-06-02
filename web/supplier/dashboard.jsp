<%-- web/supplier/dashboard.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.PurchaseDAO, mpeoa.dao.SupplierDAO, mpeoa.models.Purchase, mpeoa.models.Supplier, java.util.*, java.text.*, java.math.BigDecimal" %>
<%
    // Access Control
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    // Allow only Supplier role
    String role = loggedInUser.getRoleName();
    if (!"Supplier".equalsIgnoreCase(role)) {
        response.sendError(403, "Access Denied. Supplier access required.");
        return;
    }
    
    // Get supplier details
    SupplierDAO supplierDAO = new SupplierDAO();
    PurchaseDAO purchaseDAO = new PurchaseDAO();
    
    // Get supplier by user ID (assuming supplier is linked to user)
    Supplier supplier = supplierDAO.getSupplierByUserId(loggedInUser.getUserId());
    if (supplier == null) {
        // Fallback: try to get by name or create temp supplier object
        supplier = new Supplier();
        supplier.setSupplierId(0);
        supplier.setSupplierName(loggedInUser.getFullName());
        supplier.setEmail(loggedInUser.getEmail());
    }
    
    // Get purchase orders for this supplier
    List<Purchase> purchaseOrders = purchaseDAO.getPurchasesBySupplierId(supplier.getSupplierId());
    if (purchaseOrders == null) purchaseOrders = new ArrayList<>();
    
    // Calculate statistics
    int totalOrders = purchaseOrders.size();
    int pendingOrders = 0;
    int completedOrders = 0;
    BigDecimal totalAmount = BigDecimal.ZERO;
    BigDecimal pendingAmount = BigDecimal.ZERO;
    
    for (Purchase p : purchaseOrders) {
        totalAmount = totalAmount.add(p.getTotalAmount());
        if ("Paid".equalsIgnoreCase(p.getPaymentStatus())) {
            completedOrders++;
        } else {
            pendingOrders++;
            pendingAmount = pendingAmount.add(p.getTotalAmount());
        }
    }
    
    // Recent orders (last 5)
    List<Purchase> recentOrders = purchaseOrders.size() > 5 ? purchaseOrders.subList(0, 5) : purchaseOrders;
    
    DecimalFormat df = new DecimalFormat("#,##0.00");
    DecimalFormat sf = new DecimalFormat("#,##0");
    
    // Build initials
    String initials = "A";
    String supplierName = supplier.getSupplierName();
    if (supplierName != null && !supplierName.trim().isEmpty()) {
        String[] parts = supplierName.trim().split("\\s+");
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
    <title>Supplier Dashboard — Mpeoa Supermarket ERP</title>
    
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet"/>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@600;700;800&family=DM+Sans:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    
    <style>
        :root {
            --cream:         #F5F0E6;
            --cream-dark:    #EDE6D4;
            --cream-border:  #DDD8CE;
            --gold:          #C8923A;
            --gold-light:    #DBA85A;
            --gold-pale:     rgba(200,146,58,0.10);
            --navy:          #12223A;
            --navy-mid:      #1A3050;
            --navy-light:    #243D5C;
            --white:         #FFFFFF;
            --text-muted:    #6B6670;
            --success:       #2E7D52;
            --success-pale:  rgba(46,125,82,0.10);
            --danger:        #C0392B;
            --danger-pale:   rgba(192,57,43,0.10);
            --warning:       #D4A42B;
            --warning-pale:  rgba(212,164,43,0.10);
            --info:          #17A2B8;
            --info-pale:     rgba(23,162,184,0.10);
            --sidebar-w:     260px;
            --topbar-h:      64px;
            --radius:        12px;
            --shadow:        0 2px 16px rgba(18,34,58,0.08);
            --shadow-md:     0 4px 24px rgba(18,34,58,0.12);
            --font-display:  'Playfair Display', Georgia, serif;
            --font-body:     'DM Sans', sans-serif;
        }

        *, *::before, *::after { box-sizing: border-box; }
        body {
            font-family: var(--font-body);
            background: var(--cream);
            color: var(--navy);
            margin: 0; min-height: 100vh;
        }

        /* Sidebar */
        .sidebar {
            position: fixed; top: 0; left: 0;
            width: var(--sidebar-w); height: 100vh;
            background: var(--navy);
            display: flex; flex-direction: column;
            z-index: 1040;
            transition: transform 0.32s cubic-bezier(0.4,0,0.2,1);
            overflow-y: auto; overflow-x: hidden;
        }
        @media (max-width: 991.98px) {
            .sidebar { transform: translateX(-100%); }
            .sidebar.open { transform: translateX(0); }
        }
        .sidebar-brand {
            padding: 24px 20px 20px;
            border-bottom: 1px solid rgba(255,255,255,0.07);
            display: flex; align-items: center; gap: 12px; flex-shrink: 0;
        }
        .sidebar-logo {
            width: 40px; height: 40px;
            border-radius: 50%;
            border: 1.5px solid rgba(200,146,58,0.5);
            background: rgba(200,146,58,0.12);
            display: flex; align-items: center; justify-content: center;
            font-family: var(--font-display); font-size: 1.1rem; font-weight: 700;
            color: var(--gold-light); flex-shrink: 0;
        }
        .sidebar-brand-text { line-height: 1.2; }
        .sidebar-brand-name { font-family: var(--font-display); font-size: 0.92rem; font-weight: 700; color: var(--white); }
        .sidebar-brand-sub  { font-size: 0.68rem; font-weight: 500; color: rgba(255,255,255,0.38); letter-spacing: 0.08em; text-transform: uppercase; }
        .sidebar-close {
            display: none; position: absolute; top: 18px; right: 14px;
            background: none; border: none; color: rgba(255,255,255,0.5);
            font-size: 1.4rem; cursor: pointer;
        }
        .sidebar-close:hover { color: var(--gold-light); }
        @media (max-width: 991.98px) { .sidebar-close { display: flex; } }
        .nav-section-label {
            font-size: 0.65rem; font-weight: 600; letter-spacing: 0.12em;
            text-transform: uppercase; color: rgba(255,255,255,0.28); padding: 18px 20px 6px;
        }
        .sidebar-nav { padding: 8px 0; flex: 1; }
        .nav-item-link {
            display: flex; align-items: center; gap: 12px; padding: 11px 20px;
            color: rgba(255,255,255,0.60); text-decoration: none;
            font-size: 0.88rem; font-weight: 500;
            border-left: 3px solid transparent; transition: all 0.18s;
        }
        .nav-item-link i { font-size: 1rem; width: 18px; text-align: center; }
        .nav-item-link:hover { color: var(--white); background: rgba(255,255,255,0.05); border-left-color: rgba(200,146,58,0.4); }
        .nav-item-link.active { color: var(--gold-light); background: rgba(200,146,58,0.10); border-left-color: var(--gold); font-weight: 600; }
        .sidebar-footer {
            padding: 16px 20px; border-top: 1px solid rgba(255,255,255,0.07);
            display: flex; align-items: center; gap: 10px; flex-shrink: 0;
        }
        .sidebar-avatar {
            width: 34px; height: 34px;
            border-radius: 50%;
            background: var(--gold-pale); border: 1.5px solid rgba(200,146,58,0.4);
            display: flex; align-items: center; justify-content: center;
            font-size: 0.8rem; font-weight: 700; color: var(--gold-light);
        }
        .sidebar-admin-name { font-size: 0.8rem; font-weight: 600; color: rgba(255,255,255,0.8); }
        .sidebar-admin-role { font-size: 0.67rem; color: rgba(255,255,255,0.35); text-transform: uppercase; }
        .sidebar-logout { margin-left: auto; background: none; border: none; color: rgba(255,255,255,0.3); font-size: 1rem; cursor: pointer; }
        .sidebar-logout:hover { color: #e74c3c; }
        .sidebar-overlay { display: none; position: fixed; inset: 0; background: rgba(18,34,58,0.55); z-index: 1039; backdrop-filter: blur(2px); }
        .sidebar-overlay.show { display: block; }

        /* Main Content */
        .main-wrap { margin-left: var(--sidebar-w); min-height: 100vh; transition: margin-left 0.32s; }
        @media (max-width: 991.98px) { .main-wrap { margin-left: 0; } }

        /* Topbar */
        .topbar {
            height: var(--topbar-h);
            background: rgba(245,240,230,0.92);
            backdrop-filter: blur(12px);
            border-bottom: 1px solid var(--cream-border);
            padding: 0 28px;
            display: flex; align-items: center; gap: 16px;
            position: sticky; top: 0; z-index: 100;
        }
        .burger-btn { display: none; background: none; border: none; color: var(--navy); font-size: 1.35rem; cursor: pointer; }
        .burger-btn:hover { background: var(--gold-pale); border-radius: 6px; }
        @media (max-width: 991.98px) { .burger-btn { display: flex; } }
        .topbar-title { font-family: var(--font-display); font-size: 1.15rem; font-weight: 700; color: var(--navy); flex: 1; }
        .topbar-date { font-size: 0.78rem; color: var(--text-muted); }
        @media (max-width: 576px) { .topbar-date { display: none; } }
        .topbar-avatar { width: 36px; height: 36px; border-radius: 50%; background: var(--navy); display: flex; align-items: center; justify-content: center; font-size: 0.8rem; font-weight: 700; color: var(--gold-light); border: 2px solid var(--cream-border); }

        /* Page Body */
        .page-body { padding: 28px; }
        @media (max-width: 576px) { .page-body { padding: 16px; } }
        .page-header { margin-bottom: 28px; display: flex; justify-content: space-between; align-items: flex-start; flex-wrap: wrap; gap: 16px; }
        .page-eyebrow { font-size: 0.72rem; font-weight: 600; letter-spacing: 0.1em; text-transform: uppercase; color: var(--gold); margin-bottom: 4px; }
        .page-heading { font-family: var(--font-display); font-size: 1.7rem; font-weight: 700; color: var(--navy); margin: 0; }

        /* Supplier Badge */
        .supplier-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.7rem;
            font-weight: 600;
            margin-left: 10px;
            background: var(--info-pale);
            color: var(--info);
        }

        /* Stat Cards */
        .stat-card {
            background: var(--white);
            border-radius: var(--radius);
            padding: 20px;
            border: 1px solid var(--cream-border);
            transition: transform 0.2s, box-shadow 0.2s;
            height: 100%;
        }
        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-md);
        }
        .stat-icon {
            width: 44px; height: 44px;
            border-radius: 10px;
            background: var(--gold-pale);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
            margin-bottom: 12px;
            color: var(--gold);
        }
        .stat-value {
            font-family: var(--font-display);
            font-size: 1.5rem;
            font-weight: 700;
            margin-bottom: 4px;
            color: var(--navy);
        }
        .stat-label { font-size: 0.75rem; color: var(--text-muted); }

        /* Action Cards */
        .action-cards {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        .action-card {
            background: var(--white);
            border-radius: var(--radius);
            padding: 20px;
            text-align: center;
            border: 1px solid var(--cream-border);
            transition: all 0.3s;
            text-decoration: none;
            color: var(--navy);
            display: block;
        }
        .action-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-md);
            border-color: var(--gold);
        }
        .action-icon {
            font-size: 2rem;
            margin-bottom: 12px;
            color: var(--gold);
        }
        .action-title {
            font-weight: 700;
            font-size: 0.9rem;
            margin-bottom: 5px;
        }
        .action-desc {
            font-size: 0.7rem;
            color: var(--text-muted);
        }

        /* Content Cards */
        .content-card {
            background: var(--white);
            border-radius: var(--radius);
            border: 1px solid var(--cream-border);
            box-shadow: var(--shadow);
            overflow: hidden;
            margin-bottom: 24px;
        }
        .card-header-bar {
            padding: 16px 20px;
            border-bottom: 1px solid var(--cream-border);
            background: var(--cream-dark);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
        }
        .card-header-title {
            font-family: var(--font-display);
            font-size: 0.95rem;
            font-weight: 700;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--navy);
        }
        .btn-sm-outline {
            background: transparent;
            border: 1px solid var(--cream-border);
            color: var(--navy);
            padding: 5px 12px;
            border-radius: 6px;
            font-size: 0.7rem;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.2s;
        }
        .btn-sm-outline:hover {
            border-color: var(--gold);
            background: var(--gold-pale);
            color: var(--gold);
        }

        /* Tables */
        .table-responsive { overflow-x: auto; }
        .data-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 0.8rem;
        }
        .data-table thead th {
            background: var(--cream);
            padding: 12px 16px;
            text-align: left;
            font-size: 0.7rem;
            font-weight: 600;
            text-transform: uppercase;
            color: var(--navy);
            border-bottom: 1px solid var(--cream-border);
        }
        .data-table tbody td {
            padding: 12px 16px;
            border-bottom: 1px solid var(--cream-border);
            color: var(--navy);
        }
        .data-table tbody tr:hover {
            background: var(--cream);
        }

        /* Badges */
        .badge-pending {
            background: var(--warning-pale);
            color: var(--warning);
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 0.65rem;
            font-weight: 600;
        }
        .badge-paid {
            background: var(--success-pale);
            color: var(--success);
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 0.65rem;
            font-weight: 600;
        }

        /* Profile Section */
        .profile-card {
            background: var(--cream-dark);
            border-radius: var(--radius);
            padding: 20px;
            text-align: center;
        }
        .profile-avatar {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            background: var(--gold-pale);
            border: 2px solid var(--gold);
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            font-size: 2rem;
            font-weight: 700;
            color: var(--gold);
        }

        /* Animations */
        @keyframes fadeUp {
            from { opacity: 0; transform: translateY(16px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .animate-fade { animation: fadeUp 0.4s ease both; }
        
        .mt-3 { margin-top: 16px; }
        .text-center { text-align: center; }
        .text-muted { color: var(--text-muted); }
        .fw-bold { font-weight: 700; }
    </style>
</head>
<body>

<div class="sidebar-overlay" id="sidebarOverlay" onclick="closeSidebar()"></div>

<!-- Sidebar -->
<aside class="sidebar" id="sidebar">
    <button class="sidebar-close" onclick="closeSidebar()">
        <i class="bi bi-x-lg"></i>
    </button>
    <div class="sidebar-brand">
        <div class="sidebar-logo">MS</div>
        <div class="sidebar-brand-text">
            <div class="sidebar-brand-name">Mpeoa Supermarket</div>
            <div class="sidebar-brand-sub">Supplier Portal</div>
        </div>
    </div>
    <nav class="sidebar-nav">
        <div class="nav-section-label">Main</div>
        <a href="<%= contextPath %>/supplier/dashboard.jsp" class="nav-item-link active">
            <i class="bi bi-grid-1x2-fill"></i> Dashboard
        </a>
        
        <div class="nav-section-label">Orders</div>
        <a href="<%= contextPath %>/supplier/purchase-orders.jsp" class="nav-item-link">
            <i class="bi bi-cart-fill"></i> Purchase Orders
        </a>
        
        <div class="nav-section-label">Account</div>
        <a href="<%= contextPath %>/supplier/profile.jsp" class="nav-item-link">
            <i class="bi bi-person-circle"></i> Profile
        </a>
        <a href="<%= contextPath %>/change-password.jsp" class="nav-item-link">
            <i class="bi bi-key-fill"></i> Change Password
        </a>
    </nav>
    <div class="sidebar-footer">
        <div class="sidebar-avatar"><%= initials %></div>
        <div>
            <div class="sidebar-admin-name"><%= supplierName != null ? supplierName : "Supplier" %></div>
            <div class="sidebar-admin-role">Supplier</div>
        </div>
        <a href="<%= contextPath %>/logout" class="sidebar-logout" title="Logout">
            <i class="bi bi-box-arrow-right"></i>
        </a>
    </div>
</aside>

<!-- Main Content -->
<div class="main-wrap">
    <header class="topbar">
        <button class="burger-btn" onclick="openSidebar()"><i class="bi bi-list"></i></button>
        <span class="topbar-title">Supplier Dashboard</span>
        <span class="topbar-date">
            <i class="bi bi-calendar3 me-1"></i>
            <script>document.write(new Date().toLocaleDateString('en-ZA', {weekday:'short', year:'numeric', month:'short', day:'numeric'}));</script>
        </span>
        <div class="topbar-avatar"><%= initials %></div>
    </header>

    <main class="page-body">
        <div class="page-header">
            <div>
                <p class="page-eyebrow">Welcome back</p>
                <h1 class="page-heading">Good day, <%= supplierName != null ? supplierName.split(" ")[0] : "Supplier" %>.</h1>
                <p class="text-muted mt-2">Manage your orders and profile information.</p>
            </div>
            <div>
                <span class="supplier-badge"><i class="bi bi-box-arrow-in-right"></i> Supplier Access</span>
            </div>
        </div>

        <!-- Statistics Cards -->
        <div class="row g-3 mb-4">
            <div class="col-md-3 col-6">
                <div class="stat-card animate-fade">
                    <div class="stat-icon"><i class="bi bi-cart-fill"></i></div>
                    <div class="stat-value"><%= totalOrders %></div>
                    <div class="stat-label">Total Orders</div>
                </div>
            </div>
            <div class="col-md-3 col-6">
                <div class="stat-card animate-fade">
                    <div class="stat-icon"><i class="bi bi-clock-history"></i></div>
                    <div class="stat-value"><%= pendingOrders %></div>
                    <div class="stat-label">Pending Orders</div>
                </div>
            </div>
            <div class="col-md-3 col-6">
                <div class="stat-card animate-fade">
                    <div class="stat-icon"><i class="bi bi-check-circle-fill"></i></div>
                    <div class="stat-value"><%= completedOrders %></div>
                    <div class="stat-label">Completed Orders</div>
                </div>
            </div>
            <div class="col-md-3 col-6">
                <div class="stat-card animate-fade">
                    <div class="stat-icon"><i class="bi bi-currency-exchange"></i></div>
                    <div class="stat-value">R <%= df.format(totalAmount) %></div>
                    <div class="stat-label">Total Value</div>
                </div>
            </div>
        </div>

        <!-- Quick Action Cards -->
        <div class="action-cards">
            <a href="<%= contextPath %>/supplier/purchase-orders.jsp" class="action-card">
                <div class="action-icon"><i class="bi bi-cart-fill"></i></div>
                <div class="action-title">View Purchase Orders</div>
                <div class="action-desc">Check and manage your purchase orders</div>
            </a>
            <a href="<%= contextPath %>/supplier/profile.jsp" class="action-card">
                <div class="action-icon"><i class="bi bi-person-circle"></i></div>
                <div class="action-title">Update Profile</div>
                <div class="action-desc">Manage your contact information</div>
            </a>
            <a href="<%= contextPath %>/change-password.jsp" class="action-card">
                <div class="action-icon"><i class="bi bi-key-fill"></i></div>
                <div class="action-title">Change Password</div>
                <div class="action-desc">Update your login password</div>
            </a>
        </div>

        <div class="row g-3">
            <!-- Recent Purchase Orders -->
            <div class="col-md-8">
                <div class="content-card">
                    <div class="card-header-bar">
                        <h2 class="card-header-title">
                            <i class="bi bi-cart-fill"></i> Recent Purchase Orders
                        </h2>
                        <a href="<%= contextPath %>/supplier/purchase-orders.jsp" class="btn-sm-outline">
                            View All <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>
                    <div class="table-responsive">
                        <% if (recentOrders != null && !recentOrders.isEmpty()) { %>
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>PO Number</th>
                                        <th>Date</th>
                                        <th>Amount</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Purchase order : recentOrders) { %>
                                        <tr>
                                            <td><strong><%= order.getPurchaseOrderNumber() %></strong></td>
                                            <td><%= order.getPurchaseDate() != null ? order.getPurchaseDate() : "-" %></td>
                                            <td class="fw-bold">R <%= df.format(order.getTotalAmount()) %></td>
                                            <td>
                                                <% if ("Paid".equalsIgnoreCase(order.getPaymentStatus())) { %>
                                                    <span class="badge-paid">Paid</span>
                                                <% } else { %>
                                                    <span class="badge-pending">Pending</span>
                                                <% } %>
                                            </td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        <% } else { %>
                            <div class="text-center py-4 text-muted">
                                <i class="bi bi-cart" style="font-size: 2rem;"></i>
                                <p>No purchase orders found.</p>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- Supplier Profile & Info -->
            <div class="col-md-4">
                <div class="content-card">
                    <div class="card-header-bar">
                        <h2 class="card-header-title">
                            <i class="bi bi-person-circle"></i> Supplier Profile
                        </h2>
                    </div>
                    <div class="card-body" style="padding: 20px;">
                        <div class="profile-card">
                            <div class="profile-avatar">
                                <%= initials %>
                            </div>
                            <h5 class="mt-2"><%= supplierName != null ? supplierName : "Supplier Name" %></h5>
                            <p class="text-muted small"><i class="bi bi-envelope"></i> <%= supplier.getEmail() != null ? supplier.getEmail() : "No email" %></p>
                            <p class="text-muted small"><i class="bi bi-telephone"></i> <%= supplier.getPhone() != null ? supplier.getPhone() : "No phone" %></p>
                            <hr class="my-3">
                            <div class="text-start">
                                <p class="small mb-1"><strong>Total Orders:</strong> <%= totalOrders %></p>
                                <p class="small mb-1"><strong>Pending Amount:</strong> <span class="text-warning">R <%= df.format(pendingAmount) %></span></p>
                                <p class="small mb-0"><strong>Member Since:</strong> <%= loggedInUser.getCreatedAt() != null ? loggedInUser.getCreatedAt().toString().split(" ")[0] : "N/A" %></p>
                            </div>
                            <a href="<%= contextPath %>/supplier/profile.jsp" class="btn-sm-outline mt-3 d-block text-center">
                                Edit Profile <i class="bi bi-pencil"></i>
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Supplier Responsibilities -->
        <div class="content-card mt-3">
            <div class="card-header-bar">
                <h2 class="card-header-title">
                    <i class="bi bi-info-circle-fill"></i> Supplier Responsibilities
                </h2>
            </div>
            <div class="card-body" style="padding: 20px;">
                <div class="row">
                    <div class="col-md-6">
                        <ul style="padding-left: 20px; color: var(--text-muted); font-size: 0.85rem; line-height: 1.8;">
                            <li><i class="bi bi-check-circle-fill text-success me-1"></i> Fulfill purchase orders promptly</li>
                            <li><i class="bi bi-check-circle-fill text-success me-1"></i> Ensure product quality standards</li>
                            <li><i class="bi bi-check-circle-fill text-success me-1"></i> Provide accurate delivery schedules</li>
                            <li><i class="bi bi-check-circle-fill text-success me-1"></i> Update product availability regularly</li>
                        </ul>
                    </div>
                    <div class="col-md-6">
                        <ul style="padding-left: 20px; color: var(--text-muted); font-size: 0.85rem; line-height: 1.8;">
                            <li><i class="bi bi-check-circle-fill text-success me-1"></i> Respond to order confirmations</li>
                            <li><i class="bi bi-check-circle-fill text-success me-1"></i> Maintain competitive pricing</li>
                            <li><i class="bi bi-check-circle-fill text-success me-1"></i> Coordinate with procurement team</li>
                            <li><i class="bi bi-check-circle-fill text-success me-1"></i> Submit invoices for payment</li>
                        </ul>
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
</script>

</body>
</html>


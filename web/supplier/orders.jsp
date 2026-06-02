<%-- web/supplier/orders.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.SupplierDAO, mpeoa.models.Supplier, mpeoa.dao.PurchaseDAO, mpeoa.models.Purchase, java.util.*, java.text.*" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Supplier".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    SupplierDAO supplierDAO = new SupplierDAO();
    PurchaseDAO purchaseDAO = new PurchaseDAO();
    Supplier supplier = supplierDAO.getSupplierByUserId(loggedInUser.getUserId());
    
    List<Purchase> orders = new ArrayList<>();
    if (supplier != null && supplier.getSupplierId() > 0) {
        orders = purchaseDAO.getPurchasesBySupplierId(supplier.getSupplierId());
    }
    
    DecimalFormat df = new DecimalFormat("#,##0.00");
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Purchase Orders - Supplier Portal</title>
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
            --radius: 12px;
        }
        body {
            font-family: 'DM Sans', sans-serif;
            background: var(--cream);
            color: var(--navy);
        }
        .content-card {
            background: var(--white);
            border-radius: var(--radius);
            border: 1px solid var(--cream-border);
            overflow: hidden;
            margin: 20px;
        }
        .card-header-bar {
            padding: 16px 20px;
            border-bottom: 1px solid var(--cream-border);
            background: var(--cream-dark);
        }
        .card-header-title {
            font-family: 'Playfair Display', serif;
            font-size: 1rem;
            font-weight: 700;
            margin: 0;
        }
        .data-table {
            width: 100%;
            border-collapse: collapse;
        }
        .data-table th {
            background: var(--cream);
            padding: 12px 16px;
            font-size: 0.7rem;
            font-weight: 600;
            text-transform: uppercase;
            border-bottom: 1px solid var(--cream-border);
        }
        .data-table td {
            padding: 12px 16px;
            border-bottom: 1px solid var(--cream-border);
        }
        .badge-paid {
            background: rgba(46,125,82,0.1);
            color: var(--success);
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 0.7rem;
        }
        .badge-pending {
            background: rgba(212,164,43,0.1);
            color: var(--warning);
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 0.7rem;
        }
        .btn-back {
            background: transparent;
            border: 1px solid var(--cream-border);
            border-radius: 8px;
            padding: 8px 20px;
            text-decoration: none;
            color: var(--navy);
            display: inline-block;
            margin: 20px;
        }
        .btn-back:hover {
            border-color: var(--gold);
            color: var(--gold);
        }
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
    </style>
</head>
<body>
    <a href="<%= contextPath %>/supplier/dashboard.jsp" class="btn-back">
        <i class="bi bi-arrow-left"></i> Back to Dashboard
    </a>
    
    <div class="content-card">
        <div class="card-header-bar">
            <h2 class="card-header-title"><i class="bi bi-cart-fill"></i> Purchase Orders</h2>
        </div>
        <div style="overflow-x: auto;">
            <% if (orders != null && !orders.isEmpty()) { %>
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
                        <% for (Purchase order : orders) { %>
                            <tr>
                                <td><%= order.getPurchaseOrderNumber() %></td>
                                <td><%= order.getPurchaseDate() %></td>
                                <td>R <%= df.format(order.getTotalAmount()) %></td>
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
                <div class="empty-state">
                    <i class="bi bi-cart" style="font-size: 3rem;"></i>
                    <p>No purchase orders found.</p>
                </div>
            <% } %>
        </div>
    </div>
</body>
</html>


<%-- web/supplier/profile.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User, mpeoa.dao.SupplierDAO, mpeoa.models.Supplier" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    if (loggedInUser == null || !"Supplier".equalsIgnoreCase(loggedInUser.getRoleName())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    SupplierDAO supplierDAO = new SupplierDAO();
    Supplier supplier = supplierDAO.getSupplierByUserId(loggedInUser.getUserId());
    
    String contextPath = request.getContextPath();
    
    String initials = "S";
    String supplierName = supplier != null && supplier.getSupplierName() != null ? supplier.getSupplierName() : "Supplier";
    if (supplierName != null && !supplierName.trim().isEmpty()) {
        String[] parts = supplierName.trim().split("\\s+");
        if (parts.length >= 2) initials = "" + parts[0].charAt(0) + parts[1].charAt(0);
        else initials = "" + parts[0].charAt(0);
        initials = initials.toUpperCase();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - Supplier Portal</title>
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
            --radius: 12px;
        }
        body {
            font-family: 'DM Sans', sans-serif;
            background: var(--cream);
            color: var(--navy);
        }
        .profile-card {
            background: var(--white);
            border-radius: var(--radius);
            border: 1px solid var(--cream-border);
            padding: 30px;
            max-width: 600px;
            margin: 50px auto;
        }
        .profile-header {
            text-align: center;
            margin-bottom: 30px;
        }
        .profile-avatar {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            background: rgba(200,146,58,0.10);
            border: 2px solid var(--gold);
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            font-size: 2rem;
            font-weight: 700;
            color: var(--gold);
        }
        .btn-gold {
            background: var(--gold);
            color: white;
            border: none;
            border-radius: 8px;
            padding: 10px 20px;
            text-decoration: none;
            display: inline-block;
        }
        .btn-gold:hover { background: #DBA85A; color: white; }
        .btn-back {
            background: transparent;
            border: 1px solid var(--cream-border);
            border-radius: 8px;
            padding: 8px 20px;
            text-decoration: none;
            color: var(--navy);
            display: inline-block;
        }
        .btn-back:hover { border-color: var(--gold); color: var(--gold); }
        .table-borderless td, .table-borderless th { padding: 8px; }
    </style>
</head>
<body>
    <div style="max-width: 1200px; margin: 0 auto; padding: 20px;">
        <a href="<%= contextPath %>/supplier/dashboard.jsp" class="btn-back mb-3">
            <i class="bi bi-arrow-left"></i> Back to Dashboard
        </a>
        
        <div class="profile-card">
            <div class="profile-header">
                <div class="profile-avatar"><%= initials %></div>
                <h3>My Profile</h3>
                <p class="text-muted">Supplier Information</p>
            </div>
            
            <table class="table table-borderless">
                <tr>
                    <td><strong>Username:</strong></td>
                    <td><%= loggedInUser.getUsername() %></td>
                </tr>
                <tr>
                    <td><strong>Company Name:</strong></td>
                    <td><%= supplier != null && supplier.getSupplierName() != null ? supplier.getSupplierName() : "Not set" %></td>
                </tr>
                <tr>
                    <td><strong>Email:</strong></td>
                    <td><%= supplier != null && supplier.getEmail() != null ? supplier.getEmail() : loggedInUser.getEmail() %></td>
                </tr>
                <tr>
                    <td><strong>Phone:</strong></td>
                    <td><%= supplier != null && supplier.getPhone() != null ? supplier.getPhone() : "Not set" %></td>
                </tr>
                <tr>
                    <td><strong>Address:</strong></td>
                    <td><%= supplier != null && supplier.getAddress() != null ? supplier.getAddress() : "Not set" %></td>
                </tr>
                <tr>
                    <td><strong>Member Since:</strong></td>
                    <td><%= loggedInUser.getCreatedAt() != null ? loggedInUser.getCreatedAt().toString().split(" ")[0] : "N/A" %></td>
                </tr>
            </table>
            
            <div class="text-center mt-3">
                <a href="<%= contextPath %>/change-password.jsp" class="btn-gold">
                    <i class="bi bi-key-fill"></i> Change Password
                </a>
            </div>
        </div>
    </div>
</body>
</html>

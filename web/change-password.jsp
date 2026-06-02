<%-- web/change-password.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="mpeoa.models.User" %>
<%
    // Check if user is trying to change password
    HttpSession sessionObj = request.getSession(false);
    User tempUser = (User) sessionObj.getAttribute("tempUser");
    Boolean fromLogin = (Boolean) sessionObj.getAttribute("fromLogin");
    
    if (tempUser == null || !Boolean.TRUE.equals(fromLogin)) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    
    String error = request.getParameter("error");
    String success = request.getParameter("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Change Password - Mpeoa Supermarket ERP</title>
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
        }
        body {
            font-family: 'DM Sans', sans-serif;
            background: var(--cream);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .change-password-card {
            background: var(--white);
            border-radius: 12px;
            border: 1px solid var(--cream-border);
            box-shadow: 0 2px 16px rgba(18,34,58,0.08);
            max-width: 450px;
            width: 100%;
            margin: 20px;
        }
        .card-header {
            background: var(--navy);
            color: white;
            padding: 20px;
            text-align: center;
            border-radius: 12px 12px 0 0;
        }
        .card-header h3 {
            font-family: 'Playfair Display', serif;
            margin: 0;
        }
        .card-body {
            padding: 30px;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-label {
            display: block;
            font-size: 0.75rem;
            font-weight: 600;
            letter-spacing: 0.05em;
            text-transform: uppercase;
            color: var(--navy);
            margin-bottom: 7px;
        }
        .form-control {
            width: 100%;
            padding: 10px 14px;
            border: 1.5px solid var(--cream-border);
            border-radius: 8px;
            font-family: 'DM Sans', sans-serif;
            font-size: 0.88rem;
            outline: none;
        }
        .form-control:focus {
            border-color: var(--gold);
            box-shadow: 0 0 0 3px rgba(200,146,58,0.10);
        }
        .btn-change {
            width: 100%;
            background: var(--gold);
            color: white;
            border: none;
            border-radius: 8px;
            padding: 12px;
            font-size: 0.88rem;
            font-weight: 600;
            cursor: pointer;
        }
        .btn-change:hover {
            background: #DBA85A;
        }
        .alert {
            padding: 10px 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 0.8rem;
        }
        .alert-error {
            background: rgba(192,57,43,0.10);
            border: 1px solid rgba(192,57,43,0.25);
            color: var(--danger);
        }
        .alert-success {
            background: rgba(46,125,82,0.10);
            border: 1px solid rgba(46,125,82,0.25);
            color: var(--success);
        }
        .info-text {
            background: var(--cream);
            padding: 12px;
            border-radius: 8px;
            font-size: 0.8rem;
            color: var(--text-muted);
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <div class="change-password-card">
        <div class="card-header">
            <h3><i class="bi bi-key-fill"></i> Change Password</h3>
            <p class="mb-0 mt-2" style="opacity:0.8;">Welcome <%= tempUser.getFullName() != null ? tempUser.getFullName() : tempUser.getUsername() %></p>
        </div>
        <div class="card-body">
            <div class="info-text">
                <i class="bi bi-info-circle-fill"></i> This is your first login or your password has been reset. Please create a new password to continue.
            </div>
            
            <% if (error != null) { %>
                <div class="alert alert-error"><i class="bi bi-exclamation-circle-fill"></i> <%= error %></div>
            <% } %>
            <% if (success != null) { %>
                <div class="alert alert-success"><i class="bi bi-check-circle-fill"></i> <%= success %></div>
            <% } %>
            
            <form action="${pageContext.request.contextPath}/change-password" method="post">
                <div class="form-group">
                    <label class="form-label">New Password</label>
                    <input type="password" name="newPassword" class="form-control" placeholder="Enter new password (min 8 characters)" required>
                </div>
                <div class="form-group">
                    <label class="form-label">Confirm Password</label>
                    <input type="password" name="confirmPassword" class="form-control" placeholder="Confirm your new password" required>
                </div>
                <button type="submit" class="btn-change"><i class="bi bi-check-lg"></i> Change Password & Continue</button>
            </form>
        </div>
    </div>
</body>
</html>
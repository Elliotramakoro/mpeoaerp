<%-- web/forgot-password.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Forgot Password - Mpeoa Supermarket ERP</title>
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
        .forgot-card {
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
            padding: 25px;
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
        .btn-submit {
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
        .btn-submit:hover {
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
        .alert-info {
            background: rgba(23,162,184,0.10);
            border: 1px solid rgba(23,162,184,0.25);
            color: #17A2B8;
        }
        .back-link {
            text-align: center;
            margin-top: 20px;
        }
        .back-link a {
            color: var(--gold);
            text-decoration: none;
        }
        .back-link a:hover {
            text-decoration: underline;
        }
        .info-text {
            background: var(--cream);
            padding: 12px;
            border-radius: 8px;
            font-size: 0.8rem;
            color: var(--text-muted);
            margin-bottom: 20px;
        }
        .token-display {
            background: var(--navy);
            color: white;
            padding: 12px;
            border-radius: 8px;
            font-family: monospace;
            word-break: break-all;
            margin: 10px 0;
        }
    </style>
</head>
<body>
    <div class="forgot-card">
        <div class="card-header">
            <h3><i class="bi bi-key-fill"></i> Forgot Password</h3>
            <p class="mb-0 mt-2" style="opacity:0.8;">Reset your password</p>
        </div>
        <div class="card-body">
            <div class="info-text">
                <i class="bi bi-info-circle-fill"></i> Enter your username. If an account exists, you will receive a reset token.
            </div>
            
            <% String error = request.getParameter("error"); %>
            <% String success = request.getParameter("success"); %>
            <% String resetToken = (String) session.getAttribute("resetToken"); %>
            <% String resetUsername = (String) session.getAttribute("resetUsername"); %>
            
            <% if (error != null) { %>
                <div class="alert alert-error"><i class="bi bi-exclamation-circle-fill"></i> <%= error %></div>
            <% } %>
            <% if (success != null) { %>
                <div class="alert alert-success"><i class="bi bi-check-circle-fill"></i> <%= success %></div>
            <% } %>
            
            <% if (resetToken != null && resetUsername != null) { %>
                <div class="alert alert-info">
                    <i class="bi bi-info-circle-fill"></i>
                    <strong>Reset token generated for: <%= resetUsername %></strong><br>
                    <div class="token-display">
                        Token: <%= resetToken %>
                    </div>
                    <small>Use this token on the reset password page. This token expires in 24 hours.</small>
                    <div class="mt-2">
                        <a href="${pageContext.request.contextPath}/reset-password.jsp" class="btn-sm-outline">Go to Reset Password Page</a>
                    </div>
                </div>
                <% session.removeAttribute("resetToken"); %>
                <% session.removeAttribute("resetUsername"); %>
            <% } %>
            
            <form action="${pageContext.request.contextPath}/forgot-password" method="post">
                <div class="form-group">
                    <label class="form-label">Username or Email</label>
                    <input type="text" name="identifier" class="form-control" placeholder="Enter your username or email" required>
                </div>
                <button type="submit" class="btn-submit"><i class="bi bi-key-fill"></i> Generate Reset Token</button>
            </form>
            
            <div class="back-link">
                <a href="${pageContext.request.contextPath}/login"><i class="bi bi-arrow-left"></i> Back to Login</a>
            </div>
        </div>
    </div>
</body>
</html>
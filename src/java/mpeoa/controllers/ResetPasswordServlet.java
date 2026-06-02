// src/java/mpeoa/controllers/ResetPasswordServlet.java
package mpeoa.controllers;

import mpeoa.dao.UserDAO;
import mpeoa.models.User;
import mpeoa.utils.PasswordUtil;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/reset-password")
public class ResetPasswordServlet extends HttpServlet {
    
    private UserDAO userDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String token = request.getParameter("token");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        // Validate inputs
        if (token == null || token.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/reset-password.jsp?error=Reset token is required");
            return;
        }
        
        if (newPassword == null || newPassword.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/reset-password.jsp?token=" + token + "&error=Password is required");
            return;
        }
        
        if (newPassword.length() < 8) {
            response.sendRedirect(request.getContextPath() + "/reset-password.jsp?token=" + token + "&error=Password must be at least 8 characters");
            return;
        }
        
        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect(request.getContextPath() + "/reset-password.jsp?token=" + token + "&error=Passwords do not match");
            return;
        }
        
        // Verify token is valid
        User user = userDAO.getUserByResetToken(token.trim());
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/reset-password.jsp?error=Invalid reset token");
            return;
        }
        
        if (!userDAO.isResetTokenValid(user)) {
            response.sendRedirect(request.getContextPath() + "/forgot-password.jsp?error=Reset token has expired. Please request a new one.");
            return;
        }
        
        // Update password
        String hashedPassword = PasswordUtil.hashPassword(newPassword);
        boolean updated = userDAO.updatePassword(user.getUserId(), hashedPassword);
        
        if (updated) {
            // Clear reset token
            userDAO.clearResetToken(user.getUserId());
            response.sendRedirect(request.getContextPath() + "/reset-password.jsp?success=Password reset successfully! Please login with your new password.");
        } else {
            response.sendRedirect(request.getContextPath() + "/reset-password.jsp?token=" + token + "&error=Failed to reset password. Please try again.");
        }
    }
}
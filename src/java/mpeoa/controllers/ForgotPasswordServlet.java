// src/java/mpeoa/controllers/ForgotPasswordServlet.java
package mpeoa.controllers;

import mpeoa.dao.UserDAO;
import mpeoa.models.User;
import java.io.IOException;
import java.security.SecureRandom;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {
    
    private UserDAO userDAO;
    private static final SecureRandom random = new SecureRandom();
    
    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }
    
    private String generateToken() {
        // Generate a readable 8-character token
        String chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        StringBuilder token = new StringBuilder();
        for (int i = 0; i < 8; i++) {
            token.append(chars.charAt(random.nextInt(chars.length())));
        }
        return token.toString();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String identifier = request.getParameter("identifier");
        
        if (identifier == null || identifier.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/forgot-password.jsp?error=Username or email is required");
            return;
        }
        
        // Find user by username or email
        User user = userDAO.getUserByUsername(identifier.trim());
        if (user == null) {
            user = userDAO.getUserByEmail(identifier.trim());
        }
        
        if (user == null) {
            // For security, don't reveal that user doesn't exist
            response.sendRedirect(request.getContextPath() + "/forgot-password.jsp?error=If an account exists, a reset token will be generated");
            return;
        }
        
        // Generate reset token
        String token = generateToken();
        Timestamp expiry = Timestamp.valueOf(LocalDateTime.now().plusHours(24));
        
        // Save token to database
        boolean saved = userDAO.saveResetToken(user.getUserId(), token, expiry);
        
        if (saved) {
            // Store token in session to display to user
            HttpSession session = request.getSession();
            session.setAttribute("resetToken", token);
            session.setAttribute("resetUsername", user.getUsername());
            response.sendRedirect(request.getContextPath() + "/forgot-password.jsp?success=Reset token generated successfully!");
        } else {
            response.sendRedirect(request.getContextPath() + "/forgot-password.jsp?error=Failed to generate reset token. Please try again.");
        }
    }
}
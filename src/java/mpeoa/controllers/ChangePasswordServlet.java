// src/java/mpeoa/controllers/ChangePasswordServlet.java
package mpeoa.controllers;

import mpeoa.dao.UserDAO;
import mpeoa.models.User;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/change-password")
public class ChangePasswordServlet extends HttpServlet {
    
    private UserDAO userDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User tempUser = (User) session.getAttribute("tempUser");
        Boolean fromLogin = (Boolean) session.getAttribute("fromLogin");
        
        // Verify user is trying to change password
        if (tempUser == null || !Boolean.TRUE.equals(fromLogin)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        // Validate passwords
        if (newPassword == null || newPassword.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/change-password.jsp?error=Password is required");
            return;
        }
        
        if (newPassword.length() < 8) {
            response.sendRedirect(request.getContextPath() + "/change-password.jsp?error=Password must be at least 8 characters");
            return;
        }
        
        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect(request.getContextPath() + "/change-password.jsp?error=Passwords do not match");
            return;
        }
        
        // Change password and clear must_change_password flag
        boolean success = userDAO.changePassword(tempUser.getUserId(), newPassword);
        
        if (success) {
            // Clear temporary session attributes
            session.removeAttribute("tempUser");
            session.removeAttribute("tempUserId");
            session.removeAttribute("tempUsername");
            session.removeAttribute("fromLogin");
            
            // Get updated user (with must_change_password = FALSE)
            User updatedUser = userDAO.getUserById(tempUser.getUserId());
            
            // Set full session with updated user
            session.setAttribute("user", updatedUser);
            session.setAttribute("userId", updatedUser.getUserId());
            session.setAttribute("username", updatedUser.getUsername());
            session.setAttribute("userFullName", updatedUser.getFullName());
            session.setAttribute("userRole", updatedUser.getRoleName());
            session.setAttribute("userRoleId", updatedUser.getRoleId());
            
            System.out.println("Password changed successfully for user: " + tempUser.getUsername());
            
            // Redirect based on role
            redirectBasedOnRole(response, updatedUser);
        } else {
            response.sendRedirect(request.getContextPath() + "/change-password.jsp?error=Failed to change password. Please try again.");
        }
    }
    
    private void redirectBasedOnRole(HttpServletResponse response, User user) throws IOException {
        String role = user.getRoleName().toLowerCase();
        String contextPath = getServletContext().getContextPath();
        
        switch (role) {
            case "administrator":
                response.sendRedirect(contextPath + "/admin/dashboard");
                break;
            case "cashier":
                response.sendRedirect(contextPath + "/cashier/dashboard.jsp");
                break;
            case "manager":
                response.sendRedirect(contextPath + "/manager/dashboard.jsp");
                break;
            case "accountant":
                response.sendRedirect(contextPath + "/accountant/dashboard.jsp");
                break;
            case "inventory officer":
                response.sendRedirect(contextPath + "/inventory/dashboard.jsp");
                break;
            case "supplier":
                response.sendRedirect(contextPath + "/supplier/dashboard.jsp");
                break;
            default:
                response.sendRedirect(contextPath + "/dashboard.jsp");
                break;
        }
    }
}
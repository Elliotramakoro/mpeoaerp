// src/java/mpeoa/controllers/AddUserServlet.java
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
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/user-add")
public class AddUserServlet extends HttpServlet {
    
    private UserDAO userDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }
    
    private String getDefaultPasswordForRole(int roleId) {
        switch (roleId) {
            case 2: return "Manager@123";
            case 3: return "Accountant@123";
            case 4: return "Cashier@123";
            case 5: return "InventoryOfficer@123";
            default: return "User@123";
        }
    }
    
    private String getRoleName(int roleId) {
        switch (roleId) {
            case 2: return "Manager";
            case 3: return "Accountant";
            case 4: return "Cashier";
            case 5: return "Inventory Officer";
            default: return "User";
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        User loggedInUser = (User) session.getAttribute("user");
        if (!"Administrator".equalsIgnoreCase(loggedInUser.getRoleName())) {
            response.sendError(403, "Access Denied");
            return;
        }
        
        String username = request.getParameter("username");
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String roleIdStr = request.getParameter("roleId");
        String isActiveStr = request.getParameter("isActive");
        
        // Validation
        if (username == null || username.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp?error=Username is required");
            return;
        }
        
        if (fullName == null || fullName.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp?error=Full name is required");
            return;
        }
        
        if (email == null || email.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp?error=Email is required");
            return;
        }
        
        if (roleIdStr == null || roleIdStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp?error=Role is required");
            return;
        }
        
        // Check if username already exists
        if (userDAO.getUserByUsername(username.trim()) != null) {
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp?error=Username already exists");
            return;
        }
        
        int roleId = Integer.parseInt(roleIdStr);
        boolean isActive = "true".equalsIgnoreCase(isActiveStr);
        
        // Get role-specific default password
        String defaultPassword = getDefaultPasswordForRole(roleId);
        String roleName = getRoleName(roleId);
        
        System.out.println("Creating user: " + username);
        System.out.println("Role: " + roleName);
        System.out.println("Default password: " + defaultPassword);
        
        User newUser = new User();
        newUser.setUsername(username.trim());
        newUser.setFullName(fullName.trim());
        newUser.setEmail(email.trim());
        newUser.setPassword(defaultPassword);
        newUser.setRoleId(roleId);
        newUser.setIsActive(isActive);
        newUser.setMustChangePassword(true);
        
        boolean created = userDAO.createUser(newUser);
        
        if (created) {
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp?success=User created successfully&username=" + username.trim() + "&password=" + defaultPassword + "&role=" + roleName);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp?error=Failed to create user");
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/admin/users.jsp");
    }
}
// src/java/mpeoa/controllers/AddSupplierServlet.java
package mpeoa.controllers;

import mpeoa.dao.SupplierDAO;
import mpeoa.dao.UserDAO;
import mpeoa.models.Supplier;
import mpeoa.models.User;
import mpeoa.utils.PasswordUtil;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/supplier-add")
public class AddSupplierServlet extends HttpServlet {
    
    private SupplierDAO supplierDAO;
    private UserDAO userDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        supplierDAO = new SupplierDAO();
        userDAO = new UserDAO();
    }
    
    private String generateUsername(String supplierName) {
        String base = supplierName.trim().toLowerCase();
        base = base.replaceAll("[^a-z0-9]", "_");
        base = base.replaceAll("_+", "_");
        base = base.replaceAll("^_|_$", "");
        if (base.length() > 25) base = base.substring(0, 25);
        return "supplier_" + base;
    }
    
    private int getSupplierRoleId() {
        return 6; // Supplier role ID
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
        
        // Get form parameters
        String supplierName = request.getParameter("supplierName");
        String contactPerson = request.getParameter("contactPerson");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String address = request.getParameter("address");
        String paymentTerms = request.getParameter("paymentTerms");
        String isActiveStr = request.getParameter("isActive");
        
        // Validate required fields
        if (supplierName == null || supplierName.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers.jsp?error=Supplier name is required");
            return;
        }
        
        if (email == null || email.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers.jsp?error=Email is required");
            return;
        }
        
        boolean isActive = "true".equalsIgnoreCase(isActiveStr);
        
        // ========== 1. Create Supplier ==========
        Supplier supplier = new Supplier();
        supplier.setSupplierName(supplierName.trim());
        supplier.setContactPerson(contactPerson != null ? contactPerson.trim() : "");
        supplier.setPhone(phone != null ? phone.trim() : "");
        supplier.setEmail(email.trim());
        supplier.setAddress(address != null ? address.trim() : "");
        supplier.setPaymentTerms(paymentTerms != null ? paymentTerms.trim() : "Net 30");
        supplier.setActive(isActive);
        
        int supplierId = supplierDAO.createSupplierAndGetId(supplier);
        
        if (supplierId <= 0) {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers.jsp?error=Failed to add supplier");
            return;
        }
        
        // ========== 2. Check if email already exists ==========
        User existingUser = userDAO.getUserByEmail(email.trim());
        
        if (existingUser != null) {
            // Email already exists - link supplier to existing user if appropriate
            if ("Supplier".equalsIgnoreCase(existingUser.getRoleName())) {
                // This email belongs to a supplier, link to that user
                supplierDAO.linkSupplierToUser(supplierId, existingUser.getUserId());
                response.sendRedirect(request.getContextPath() + "/admin/suppliers.jsp?success=Supplier added successfully&linked=true");
            } else {
                // Email belongs to a non-supplier, generate a unique email
                String uniqueEmail = "supplier_" + supplierId + "@" + email.trim().split("@")[1];
                
                User supplierUser = new User();
                supplierUser.setUsername(generateUsername(supplierName) + "_" + supplierId);
                supplierUser.setPassword("Supplier@123");
                supplierUser.setEmail(uniqueEmail);
                supplierUser.setFullName(supplierName.trim());
                supplierUser.setRoleId(getSupplierRoleId());
                supplierUser.setIsActive(isActive);
                supplierUser.setMustChangePassword(true);
                
                boolean userCreated = userDAO.createUser(supplierUser);
                
                if (userCreated) {
                    User newUser = userDAO.getUserByUsername(supplierUser.getUsername());
                    if (newUser != null) {
                        supplierDAO.linkSupplierToUser(supplierId, newUser.getUserId());
                    }
                    response.sendRedirect(request.getContextPath() + "/admin/suppliers.jsp?success=Supplier added successfully&username=" + supplierUser.getUsername() + "&password=Supplier@123");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/suppliers.jsp?error=Supplier added but failed to create user account (email conflict)");
                }
            }
            return;
        }
        
        // ========== 3. Create new user account (email doesn't exist) ==========
        String username = generateUsername(supplierName);
        String defaultPassword = "Supplier@123";
        
        // Check if username already exists
        User existingUsername = userDAO.getUserByUsername(username);
        if (existingUsername != null) {
            username = username + "_" + supplierId;
        }
        
        User supplierUser = new User();
        supplierUser.setUsername(username);
        supplierUser.setPassword(defaultPassword);
        supplierUser.setEmail(email.trim());
        supplierUser.setFullName(supplierName.trim());
        supplierUser.setRoleId(getSupplierRoleId());
        supplierUser.setIsActive(isActive);
        supplierUser.setMustChangePassword(true);
        
        boolean userCreated = userDAO.createUser(supplierUser);
        
        if (userCreated) {
            User newUser = userDAO.getUserByUsername(username);
            if (newUser != null) {
                supplierDAO.linkSupplierToUser(supplierId, newUser.getUserId());
            }
            response.sendRedirect(request.getContextPath() + "/admin/suppliers.jsp?success=Supplier added successfully with user account&username=" + username + "&password=" + defaultPassword);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/suppliers.jsp?error=Supplier added but failed to create user account");
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/admin/suppliers.jsp");
    }
}
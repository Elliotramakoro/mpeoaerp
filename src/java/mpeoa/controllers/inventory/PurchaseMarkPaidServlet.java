// src/java/mpeoa/controllers/inventory/PurchaseMarkPaidServlet.java
package mpeoa.controllers.inventory;

import mpeoa.dao.PurchaseDAO;
import mpeoa.models.User;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/inventory/purchase-pay")
public class PurchaseMarkPaidServlet extends HttpServlet {
    
    private PurchaseDAO purchaseDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        purchaseDAO = new PurchaseDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        User loggedInUser = (User) session.getAttribute("user");
        if (!"Inventory Officer".equalsIgnoreCase(loggedInUser.getRoleName())) {
            response.sendError(403, "Access Denied");
            return;
        }
        
        String purchaseIdStr = request.getParameter("id");
        if (purchaseIdStr == null || purchaseIdStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Purchase ID required");
            return;
        }
        
        try {
            int purchaseId = Integer.parseInt(purchaseIdStr);
            boolean updated = purchaseDAO.updatePaymentStatus(purchaseId, "Paid");
            
            if (updated) {
                response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?success=Purchase order marked as paid");
            } else {
                response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Failed to update payment status");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Invalid purchase ID");
        }
    }
}
// src/java/mpeoa/controllers/inventory/PurchaseViewServlet.java
package mpeoa.controllers.inventory;

import mpeoa.dao.PurchaseDAO;
import mpeoa.models.Purchase;
import mpeoa.models.PurchaseItem;
import mpeoa.models.User;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/inventory/purchase-view")
public class PurchaseViewServlet extends HttpServlet {
    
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
        
        String purchaseIdStr = request.getParameter("id");
        if (purchaseIdStr == null || purchaseIdStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Purchase ID required");
            return;
        }
        
        try {
            int purchaseId = Integer.parseInt(purchaseIdStr);
            Purchase purchase = purchaseDAO.getPurchaseById(purchaseId);
            List<PurchaseItem> items = purchaseDAO.getPurchaseItems(purchaseId);
            
            request.setAttribute("purchase", purchase);
            request.setAttribute("items", items);
            request.getRequestDispatcher("/inventory/purchase-detail.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Invalid purchase ID");
        }
    }
}
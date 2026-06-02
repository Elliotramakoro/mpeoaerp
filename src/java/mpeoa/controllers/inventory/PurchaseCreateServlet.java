// src/java/mpeoa/controllers/inventory/PurchaseCreateServlet.java
package mpeoa.controllers.inventory;

import mpeoa.dao.PurchaseDAO;
import mpeoa.dao.ProductDAO;
import mpeoa.models.Purchase;
import mpeoa.models.PurchaseItem;
import mpeoa.models.User;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/inventory/purchase-create")
public class PurchaseCreateServlet extends HttpServlet {
    
    private PurchaseDAO purchaseDAO;
    private ProductDAO productDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        purchaseDAO = new PurchaseDAO();
        productDAO = new ProductDAO();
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
        if (!"Inventory Officer".equalsIgnoreCase(loggedInUser.getRoleName())) {
            response.sendError(403, "Access Denied");
            return;
        }
        
        try {
            // Get form parameters
            String supplierIdStr = request.getParameter("supplierId");
            String purchaseDateStr = request.getParameter("purchaseDate");
            String notes = request.getParameter("notes");
            
            String[] productIds = request.getParameterValues("productId[]");
            String[] quantities = request.getParameterValues("quantity[]");
            String[] unitPrices = request.getParameterValues("unitPrice[]");
            
            // Validate
            if (supplierIdStr == null || supplierIdStr.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Supplier is required");
                return;
            }
            
            if (productIds == null || productIds.length == 0) {
                response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=At least one product is required");
                return;
            }
            
            int supplierId = Integer.parseInt(supplierIdStr);
            
            // Parse date
            Date purchaseDate;
            if (purchaseDateStr != null && !purchaseDateStr.isEmpty()) {
                purchaseDate = Date.valueOf(purchaseDateStr);
            } else {
                purchaseDate = new Date(System.currentTimeMillis());
            }
            
            // Generate PO number
            String poNumber = generatePONumber();
            
            // Create purchase order
            Purchase purchase = new Purchase();
            purchase.setPurchaseOrderNumber(poNumber);
            purchase.setSupplierId(supplierId);
            purchase.setPurchaseDate(purchaseDate);
            purchase.setNotes(notes);
            purchase.setPaymentStatus("Pending");
            purchase.setCreatedBy(loggedInUser.getUserId());
            
            // Create purchase items
            List<PurchaseItem> items = new ArrayList<>();
            BigDecimal totalAmount = BigDecimal.ZERO;
            
            for (int i = 0; i < productIds.length; i++) {
                if (productIds[i] != null && !productIds[i].isEmpty() && 
                    quantities[i] != null && !quantities[i].isEmpty() &&
                    unitPrices[i] != null && !unitPrices[i].isEmpty()) {
                    
                    int productId = Integer.parseInt(productIds[i]);
                    int quantity = Integer.parseInt(quantities[i]);
                    BigDecimal unitPrice = new BigDecimal(unitPrices[i]);
                    BigDecimal itemTotal = unitPrice.multiply(new BigDecimal(quantity));
                    totalAmount = totalAmount.add(itemTotal);
                    
                    PurchaseItem item = new PurchaseItem();
                    item.setProductId(productId);
                    item.setQuantity(quantity);
                    item.setUnitPrice(unitPrice);
                    item.setTotalPrice(itemTotal);
                    items.add(item);
                }
            }
            
            purchase.setTotalAmount(totalAmount);
            purchase.setItems(items);
            
            // Save to database
            boolean created = purchaseDAO.createPurchase(purchase);
            
            if (created) {
                response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?success=Purchase Order " + poNumber + " created successfully");
            } else {
                response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Failed to create purchase order");
            }
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Invalid number format");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/inventory/purchases.jsp?error=Error: " + e.getMessage());
        }
    }
    
    private String generatePONumber() {
        SimpleDateFormat sdf = new SimpleDateFormat("yyyyMMdd");
        String datePart = sdf.format(new java.util.Date());
        int randomNum = (int)(Math.random() * 1000);
        return "PO-" + datePart + "-" + randomNum;
    }
}
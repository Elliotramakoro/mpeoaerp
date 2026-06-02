// src/java/mpeoa/dao/PurchaseDAO.java
package mpeoa.dao;

import mpeoa.models.Purchase;
import mpeoa.models.PurchaseItem;
import mpeoa.utils.DatabaseUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PurchaseDAO {
    
    public List<Purchase> getAllPurchases() {
        List<Purchase> purchases = new ArrayList<>();
        String sql = "SELECT p.*, s.supplier_name, u.username as received_by_name " +
                    "FROM purchases p " +
                    "LEFT JOIN suppliers s ON p.supplier_id = s.supplier_id " +
                    "LEFT JOIN users u ON p.received_by = u.user_id " +
                    "ORDER BY p.purchase_date DESC";
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                Purchase purchase = new Purchase();
                purchase.setPurchaseId(rs.getInt("purchase_id"));
                purchase.setPurchaseOrderNumber(rs.getString("purchase_order_number"));
                purchase.setSupplierId(rs.getInt("supplier_id"));
                purchase.setSupplierName(rs.getString("supplier_name"));
                purchase.setTotalAmount(rs.getBigDecimal("total_amount"));
                purchase.setPurchaseDate(rs.getDate("purchase_date"));
                purchase.setPaymentStatus(rs.getString("payment_status"));
                purchase.setDeliveredBy(rs.getString("delivered_by"));
                purchase.setReceivedBy(rs.getInt("received_by"));
                purchase.setReceivedByName(rs.getString("received_by_name"));
                purchase.setCreatedAt(rs.getTimestamp("created_at"));
                purchases.add(purchase);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return purchases;
    }
    
    public Purchase getPurchaseById(int purchaseId) {
        String sql = "SELECT p.*, s.supplier_name, u.username as received_by_name " +
                    "FROM purchases p " +
                    "LEFT JOIN suppliers s ON p.supplier_id = s.supplier_id " +
                    "LEFT JOIN users u ON p.received_by = u.user_id " +
                    "WHERE p.purchase_id = ?";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, purchaseId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                Purchase purchase = new Purchase();
                purchase.setPurchaseId(rs.getInt("purchase_id"));
                purchase.setPurchaseOrderNumber(rs.getString("purchase_order_number"));
                purchase.setSupplierId(rs.getInt("supplier_id"));
                purchase.setSupplierName(rs.getString("supplier_name"));
                purchase.setTotalAmount(rs.getBigDecimal("total_amount"));
                purchase.setPurchaseDate(rs.getDate("purchase_date"));
                purchase.setPaymentStatus(rs.getString("payment_status"));
                purchase.setDeliveredBy(rs.getString("delivered_by"));
                purchase.setReceivedBy(rs.getInt("received_by"));
                purchase.setReceivedByName(rs.getString("received_by_name"));
                purchase.setCreatedAt(rs.getTimestamp("created_at"));
                return purchase;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    public List<PurchaseItem> getPurchaseItems(int purchaseId) {
        List<PurchaseItem> items = new ArrayList<>();
        String sql = "SELECT pi.*, p.product_name FROM purchase_items pi " +
                    "LEFT JOIN products p ON pi.product_id = p.product_id " +
                    "WHERE pi.purchase_id = ?";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, purchaseId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                PurchaseItem item = new PurchaseItem();
                item.setPurchaseItemId(rs.getInt("purchase_item_id"));
                item.setPurchaseId(rs.getInt("purchase_id"));
                item.setProductId(rs.getInt("product_id"));
                item.setProductName(rs.getString("product_name"));
                item.setQuantity(rs.getInt("quantity"));
                item.setUnitPrice(rs.getBigDecimal("unit_cost"));   // Changed from unit_price to unit_cost
                item.setTotalPrice(rs.getBigDecimal("total_cost")); // Changed from total_price to total_cost
                items.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return items;
    }
    
    public int getPurchaseCount() {
        String sql = "SELECT COUNT(*) FROM purchases";
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    public boolean createPurchase(Purchase purchase) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        PreparedStatement itemPstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseUtil.getConnection();
            conn.setAutoCommit(false);
            
            // Generate purchase order number if not set
            if (purchase.getPurchaseOrderNumber() == null || purchase.getPurchaseOrderNumber().isEmpty()) {
                String poNumber = generatePONumber();
                purchase.setPurchaseOrderNumber(poNumber);
            }
            
            // Insert purchase - removed notes and created_by if columns don't exist
            String sql = "INSERT INTO purchases (purchase_order_number, supplier_id, total_amount, purchase_date, payment_status) " +
                        "VALUES (?, ?, ?, ?, ?)";
            
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            pstmt.setString(1, purchase.getPurchaseOrderNumber());
            pstmt.setInt(2, purchase.getSupplierId());
            pstmt.setBigDecimal(3, purchase.getTotalAmount());
            pstmt.setDate(4, purchase.getPurchaseDate());
            pstmt.setString(5, purchase.getPaymentStatus() != null ? purchase.getPaymentStatus() : "Pending");
            
            int affectedRows = pstmt.executeUpdate();
            
            if (affectedRows > 0) {
                rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    int purchaseId = rs.getInt(1);
                    purchase.setPurchaseId(purchaseId);
                    
                    // Insert purchase items with correct column names
                    if (purchase.getItems() != null && !purchase.getItems().isEmpty()) {
                        String itemSql = "INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost, total_cost) " +
                                        "VALUES (?, ?, ?, ?, ?)";
                        itemPstmt = conn.prepareStatement(itemSql);
                        
                        for (PurchaseItem item : purchase.getItems()) {
                            itemPstmt.setInt(1, purchaseId);
                            itemPstmt.setInt(2, item.getProductId());
                            itemPstmt.setInt(3, item.getQuantity());
                            itemPstmt.setBigDecimal(4, item.getUnitPrice());
                            itemPstmt.setBigDecimal(5, item.getTotalPrice());
                            itemPstmt.addBatch();
                        }
                        itemPstmt.executeBatch();
                    }
                    
                    conn.commit();
                    return true;
                }
            }
            
            conn.rollback();
            return false;
            
        } catch (SQLException e) {
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            return false;
        } finally {
            try {
                if (rs != null) rs.close();
                if (pstmt != null) pstmt.close();
                if (itemPstmt != null) itemPstmt.close();
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    public boolean updatePurchase(Purchase purchase) {
        String sql = "UPDATE purchases SET supplier_id = ?, total_amount = ?, purchase_date = ?, " +
                    "payment_status = ? WHERE purchase_id = ?";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, purchase.getSupplierId());
            pstmt.setBigDecimal(2, purchase.getTotalAmount());
            pstmt.setDate(3, purchase.getPurchaseDate());
            pstmt.setString(4, purchase.getPaymentStatus());
            pstmt.setInt(5, purchase.getPurchaseId());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean updatePaymentStatus(int purchaseId, String status) {
        String sql = "UPDATE purchases SET payment_status = ? WHERE purchase_id = ?";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, status);
            pstmt.setInt(2, purchaseId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean markAsPaid(int purchaseId) {
        return updatePaymentStatus(purchaseId, "Paid");
    }
    
    public boolean deletePurchase(int purchaseId) {
        Connection conn = null;
        PreparedStatement deleteItemsStmt = null;
        PreparedStatement deletePurchaseStmt = null;
        
        try {
            conn = DatabaseUtil.getConnection();
            conn.setAutoCommit(false);
            
            // Delete purchase items first
            String deleteItemsSql = "DELETE FROM purchase_items WHERE purchase_id = ?";
            deleteItemsStmt = conn.prepareStatement(deleteItemsSql);
            deleteItemsStmt.setInt(1, purchaseId);
            deleteItemsStmt.executeUpdate();
            
            // Delete purchase
            String deletePurchaseSql = "DELETE FROM purchases WHERE purchase_id = ?";
            deletePurchaseStmt = conn.prepareStatement(deletePurchaseSql);
            deletePurchaseStmt.setInt(1, purchaseId);
            int affectedRows = deletePurchaseStmt.executeUpdate();
            
            conn.commit();
            return affectedRows > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            return false;
        } finally {
            try {
                if (deleteItemsStmt != null) deleteItemsStmt.close();
                if (deletePurchaseStmt != null) deletePurchaseStmt.close();
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    public List<Purchase> getPurchasesBySupplierId(int supplierId) {
        List<Purchase> purchases = new ArrayList<>();
        String sql = "SELECT * FROM purchases WHERE supplier_id = ? ORDER BY purchase_date DESC";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, supplierId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Purchase purchase = new Purchase();
                purchase.setPurchaseId(rs.getInt("purchase_id"));
                purchase.setPurchaseOrderNumber(rs.getString("purchase_order_number"));
                purchase.setSupplierId(rs.getInt("supplier_id"));
                purchase.setPurchaseDate(rs.getDate("purchase_date"));
                purchase.setTotalAmount(rs.getBigDecimal("total_amount"));
                purchase.setPaymentStatus(rs.getString("payment_status"));
                purchases.add(purchase);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return purchases;
    }
    
    public List<Purchase> getPendingPurchases() {
        List<Purchase> purchases = new ArrayList<>();
        String sql = "SELECT p.*, s.supplier_name FROM purchases p " +
                     "LEFT JOIN suppliers s ON p.supplier_id = s.supplier_id " +
                     "WHERE p.payment_status = 'Pending' ORDER BY p.purchase_date ASC";
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Purchase purchase = new Purchase();
                purchase.setPurchaseId(rs.getInt("purchase_id"));
                purchase.setPurchaseOrderNumber(rs.getString("purchase_order_number"));
                purchase.setSupplierName(rs.getString("supplier_name"));
                purchase.setTotalAmount(rs.getBigDecimal("total_amount"));
                purchase.setPurchaseDate(rs.getDate("purchase_date"));
                purchase.setPaymentStatus(rs.getString("payment_status"));
                purchases.add(purchase);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return purchases;
    }
    
    public List<Purchase> getRecentPurchases(int limit) {
        List<Purchase> purchases = new ArrayList<>();
        String sql = "SELECT p.*, s.supplier_name FROM purchases p " +
                     "LEFT JOIN suppliers s ON p.supplier_id = s.supplier_id " +
                     "ORDER BY p.purchase_date DESC LIMIT ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, limit);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Purchase purchase = new Purchase();
                purchase.setPurchaseId(rs.getInt("purchase_id"));
                purchase.setPurchaseOrderNumber(rs.getString("purchase_order_number"));
                purchase.setSupplierName(rs.getString("supplier_name"));
                purchase.setTotalAmount(rs.getBigDecimal("total_amount"));
                purchase.setPurchaseDate(rs.getDate("purchase_date"));
                purchase.setPaymentStatus(rs.getString("payment_status"));
                purchases.add(purchase);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return purchases;
    }
    
    private String generatePONumber() {
        String sql = "SELECT COUNT(*) FROM purchases";
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
                int count = rs.getInt(1) + 1;
                return "PO-" + System.currentTimeMillis() + "-" + count;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "PO-" + System.currentTimeMillis();
    }
}
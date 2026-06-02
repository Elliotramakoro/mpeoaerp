// src/java/mpeoa/models/Supplier.java
package mpeoa.models;

import java.sql.Timestamp;

public class Supplier {
    private int supplierId;
    private String supplierName;
    private String contactPerson;
    private String phone;
    private String email;
    private String address;
    private String paymentTerms;
    private boolean isActive;
    private int userId;           // Links to user account for login
    private Timestamp createdAt;
    
    public Supplier() {
        this.isActive = true;
        this.userId = 0;
    }
    
    public Supplier(String supplierName, String contactPerson, String phone, String email, String address) {
        this.supplierName = supplierName;
        this.contactPerson = contactPerson;
        this.phone = phone;
        this.email = email;
        this.address = address;
        this.isActive = true;
        this.userId = 0;
    }
    
    // ========== Getters and Setters ==========
    
    public int getSupplierId() {
        return supplierId;
    }
    
    public void setSupplierId(int supplierId) {
        this.supplierId = supplierId;
    }
    
    public String getSupplierName() {
        return supplierName;
    }
    
    public void setSupplierName(String supplierName) {
        this.supplierName = supplierName;
    }
    
    public String getContactPerson() {
        return contactPerson;
    }
    
    public void setContactPerson(String contactPerson) {
        this.contactPerson = contactPerson;
    }
    
    public String getPhone() {
        return phone;
    }
    
    public void setPhone(String phone) {
        this.phone = phone;
    }
    
    public String getEmail() {
        return email;
    }
    
    public void setEmail(String email) {
        this.email = email;
    }
    
    public String getAddress() {
        return address;
    }
    
    public void setAddress(String address) {
        this.address = address;
    }
    
    public String getPaymentTerms() {
        return paymentTerms;
    }
    
    public void setPaymentTerms(String paymentTerms) {
        this.paymentTerms = paymentTerms;
    }
    
    public boolean isActive() {
        return isActive;
    }
    
    public void setActive(boolean active) {
        isActive = active;
    }
    
    public int getUserId() {
        return userId;
    }
    
    public void setUserId(int userId) {
        this.userId = userId;
    }
    
    public Timestamp getCreatedAt() {
        return createdAt;
    }
    
    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
    
    // ========== Helper Methods ==========
    
    public boolean hasUserAccount() {
        return userId > 0;
    }
    
    public String getLoginUsername() {
        // Username is generated from supplier name
        if (supplierName == null || supplierName.isEmpty()) {
            return "";
        }
        String base = supplierName.trim().toLowerCase();
        base = base.replaceAll("[^a-z0-9]", "_");
        base = base.replaceAll("_+", "_");
        base = base.replaceAll("^_|_$", "");
        if (base.length() > 25) base = base.substring(0, 25);
        return "supplier_" + base;
    }
    
    @Override
    public String toString() {
        return "Supplier{" +
                "supplierId=" + supplierId +
                ", supplierName='" + supplierName + '\'' +
                ", contactPerson='" + contactPerson + '\'' +
                ", phone='" + phone + '\'' +
                ", email='" + email + '\'' +
                ", isActive=" + isActive +
                ", userId=" + userId +
                '}';
    }
}
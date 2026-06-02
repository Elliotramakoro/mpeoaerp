// src/java/mpeoa/models/User.java
package mpeoa.models;

import java.sql.Timestamp;

public class User {
    private int userId;
    private String username;
    private String password;
    private String email;
    private String fullName;
    private int roleId;
    private String roleName;
    private boolean isActive;
    private boolean mustChangePassword;  // Force password change on next login
    private Timestamp lastLogin;
    private Timestamp createdAt;
    
    // Forgot Password fields
    private String resetToken;
    private Timestamp resetTokenExpiry;
    
    public User() {
        this.isActive = true;
        this.mustChangePassword = true;  // New users must change password by default
    }
    
    public User(String username, String password, String email, String fullName, int roleId) {
        this.username = username;
        this.password = password;
        this.email = email;
        this.fullName = fullName;
        this.roleId = roleId;
        this.isActive = true;
        this.mustChangePassword = true;  // New users must change password
    }
    
    // ========== Getters and Setters ==========
    
    public int getUserId() {
        return userId;
    }
    
    public void setUserId(int userId) {
        this.userId = userId;
    }
    
    public String getUsername() {
        return username;
    }
    
    public void setUsername(String username) {
        this.username = username;
    }
    
    public String getPassword() {
        return password;
    }
    
    public void setPassword(String password) {
        this.password = password;
    }
    
    public String getEmail() {
        return email;
    }
    
    public void setEmail(String email) {
        this.email = email;
    }
    
    public String getFullName() {
        return fullName;
    }
    
    public void setFullName(String fullName) {
        this.fullName = fullName;
    }
    
    public int getRoleId() {
        return roleId;
    }
    
    public void setRoleId(int roleId) {
        this.roleId = roleId;
    }
    
    public String getRoleName() {
        return roleName;
    }
    
    public void setRoleName(String roleName) {
        this.roleName = roleName;
    }
    
    public boolean isIsActive() {
        return isActive;
    }
    
    public void setIsActive(boolean isActive) {
        this.isActive = isActive;
    }
    
    public boolean isMustChangePassword() {
        return mustChangePassword;
    }
    
    public void setMustChangePassword(boolean mustChangePassword) {
        this.mustChangePassword = mustChangePassword;
    }
    
    public Timestamp getLastLogin() {
        return lastLogin;
    }
    
    public void setLastLogin(Timestamp lastLogin) {
        this.lastLogin = lastLogin;
    }
    
    public Timestamp getCreatedAt() {
        return createdAt;
    }
    
    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
    
    // ========== Forgot Password Getters and Setters ==========
    
    public String getResetToken() {
        return resetToken;
    }
    
    public void setResetToken(String resetToken) {
        this.resetToken = resetToken;
    }
    
    public Timestamp getResetTokenExpiry() {
        return resetTokenExpiry;
    }
    
    public void setResetTokenExpiry(Timestamp resetTokenExpiry) {
        this.resetTokenExpiry = resetTokenExpiry;
    }
    
    // ========== Helper Methods ==========
    
    public boolean needsPasswordChange() {
        return mustChangePassword;
    }
    
    public boolean isResetTokenValid() {
        if (resetToken == null || resetTokenExpiry == null) {
            return false;
        }
        Timestamp now = new Timestamp(System.currentTimeMillis());
        return resetTokenExpiry.after(now);
    }
    
    @Override
    public String toString() {
        return "User{" +
                "userId=" + userId +
                ", username='" + username + '\'' +
                ", email='" + email + '\'' +
                ", fullName='" + fullName + '\'' +
                ", roleName='" + roleName + '\'' +
                ", isActive=" + isActive +
                ", mustChangePassword=" + mustChangePassword +
                ", hasResetToken=" + (resetToken != null) +
                '}';
    }
}
package mpeoa.models;

public class SystemSettings {
    private String siteName;
    private String siteLogo;
    private String currency;
    private int taxRate;
    private String sessionTimeout;
    private boolean maintenanceMode;
    
    public SystemSettings() {
        this.siteName = "Mpeoa Supermarket";
        this.currency = "ZAR";
        this.taxRate = 15;
        this.sessionTimeout = "30";
        this.maintenanceMode = false;
    }
    
    public String getSiteName() {
        return siteName;
    }
    
    public void setSiteName(String siteName) {
        this.siteName = siteName;
    }
    
    public String getSiteLogo() {
        return siteLogo;
    }
    
    public void setSiteLogo(String siteLogo) {
        this.siteLogo = siteLogo;
    }
    
    public String getCurrency() {
        return currency;
    }
    
    public void setCurrency(String currency) {
        this.currency = currency;
    }
    
    public int getTaxRate() {
        return taxRate;
    }
    
    public void setTaxRate(int taxRate) {
        this.taxRate = taxRate;
    }
    
    public String getSessionTimeout() {
        return sessionTimeout;
    }
    
    public void setSessionTimeout(String sessionTimeout) {
        this.sessionTimeout = sessionTimeout;
    }
    
    public boolean isMaintenanceMode() {
        return maintenanceMode;
    }
    
    public void setMaintenanceMode(boolean maintenanceMode) {
        this.maintenanceMode = maintenanceMode;
    }
}
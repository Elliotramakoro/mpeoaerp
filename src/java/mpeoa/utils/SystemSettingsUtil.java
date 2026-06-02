package mpeoa.utils;

import mpeoa.models.SystemSettings;
import jakarta.servlet.ServletContext;

public class SystemSettingsUtil {
    
    public static SystemSettings loadSettings(ServletContext context) {
        SystemSettings settings = new SystemSettings();
        
        if (context != null) {
            String sessionTimeout = context.getInitParameter("session.timeout");
            if (sessionTimeout != null && !sessionTimeout.isEmpty()) {
                settings.setSessionTimeout(sessionTimeout);
            }
            
            String taxRate = context.getInitParameter("tax.rate");
            if (taxRate != null && !taxRate.isEmpty()) {
                try {
                    settings.setTaxRate(Integer.parseInt(taxRate));
                } catch (NumberFormatException e) {
                    // Use default
                }
            }
        }
        
        return settings;
    }
    
    public static SystemSettings getDefaultSettings() {
        return new SystemSettings();
    }
}
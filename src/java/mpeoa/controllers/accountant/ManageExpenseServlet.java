// src/java/mpeoa/controllers/accountant/ManageExpenseServlet.java
package mpeoa.controllers.accountant;

import mpeoa.dao.ExpenseDAO;
import mpeoa.models.Expense;
import mpeoa.models.User;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/accountant/manage-expense")
public class ManageExpenseServlet extends HttpServlet {
    
    private ExpenseDAO expenseDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        expenseDAO = new ExpenseDAO();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("add".equalsIgnoreCase(action)) {
            addExpense(request, response);
        } else if ("update".equalsIgnoreCase(action)) {
            updateExpense(request, response);
        } else if ("delete".equalsIgnoreCase(action)) {
            deleteExpense(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/accountant/expenses.jsp?error=Invalid action");
        }
    }
    
    private void addExpense(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        User loggedInUser = (User) session.getAttribute("user");
        if (!"Accountant".equalsIgnoreCase(loggedInUser.getRoleName()) && 
            !"Administrator".equalsIgnoreCase(loggedInUser.getRoleName())) {
            response.sendError(403, "Access Denied");
            return;
        }
        
        // Get form parameters
        String expenseCategory = request.getParameter("expenseCategory");
        String description = request.getParameter("description");
        String amountStr = request.getParameter("amount");
        String expenseDateStr = request.getParameter("expenseDate");
        String paymentMethod = request.getParameter("paymentMethod");
        String receiptNumber = request.getParameter("receiptNumber");
        
        // Validate required fields
        if (expenseCategory == null || expenseCategory.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/accountant/expenses.jsp?error=Expense category is required");
            return;
        }
        
        if (amountStr == null || amountStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/accountant/expenses.jsp?error=Amount is required");
            return;
        }
        
        if (expenseDateStr == null || expenseDateStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/accountant/expenses.jsp?error=Expense date is required");
            return;
        }
        
        // Parse amount
        BigDecimal amount;
        try {
            amount = new BigDecimal(amountStr);
            if (amount.compareTo(BigDecimal.ZERO) <= 0) {
                response.sendRedirect(request.getContextPath() + "/accountant/expenses.jsp?error=Amount must be greater than 0");
                return;
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/accountant/expenses.jsp?error=Invalid amount format");
            return;
        }
        
        // Parse date
        Date expenseDate;
        try {
            expenseDate = Date.valueOf(expenseDateStr);
        } catch (IllegalArgumentException e) {
            response.sendRedirect(request.getContextPath() + "/accountant/expenses.jsp?error=Invalid date format");
            return;
        }
        
        // Create expense object
        Expense expense = new Expense();
        expense.setExpenseCategory(expenseCategory.trim());
        expense.setDescription(description != null ? description.trim() : "");
        expense.setAmount(amount);
        expense.setExpenseDate(expenseDate);
        expense.setPaymentMethod(paymentMethod != null ? paymentMethod : "Cash");
        expense.setReceiptNumber(receiptNumber != null ? receiptNumber.trim() : "");
        expense.setRecordedBy(loggedInUser.getUserId());
        expense.setStatus("Pending");
        
        // Save to database
        boolean created = expenseDAO.createExpense(expense);
        
        if (created) {
            response.sendRedirect(request.getContextPath() + "/accountant/expenses.jsp?success=Expense recorded successfully. It will be reviewed by the manager.");
        } else {
            response.sendRedirect(request.getContextPath() + "/accountant/expenses.jsp?error=Failed to record expense. Please try again.");
        }
    }
    
    private void updateExpense(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Implementation for updating expense
        // To be added later
    }
    
    private void deleteExpense(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Implementation for deleting expense
        // To be added later
    }
}
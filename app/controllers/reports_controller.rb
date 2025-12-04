class ReportsController < ApplicationController
  def index
    view_user = get_view_user
    
    if view_user.nil? && current_user.admin?
      # Aggregate view - all users
      @total_income = Transaction.income.sum(:amount)
      @total_expense = Transaction.expense.sum(:amount)
      @total_loan_taken = Transaction.loan_taken.sum(:amount)
      @total_loan_returned = Transaction.loan_returned.sum(:amount)
      @net_loan = @total_loan_taken - @total_loan_returned
      # Current holding = sum of all users' last transaction balances (includes transfers)
      @current_holding = User.all.sum do |u|
        last_t = u.transactions.order(date: :desc, id: :desc).first
        last_t ? last_t.running_balance : 0.0
      end
      
      # Monthly breakdown
      @year = params[:year] || Date.today.year
      @year = @year.to_i
      
      # Monthly summaries
      @monthly_totals = {}
      (1..12).each do |month|
        month_start = Date.new(@year, month, 1)
        month_end = month_start.end_of_month
        
        income = Transaction.where(date: month_start..month_end, transaction_type: 'income').sum(:amount)
        expense = Transaction.where(date: month_start..month_end, transaction_type: 'expense').sum(:amount)
        loan_taken = Transaction.where(date: month_start..month_end, transaction_type: 'loan_taken').sum(:amount)
        loan_returned = Transaction.where(date: month_start..month_end, transaction_type: 'loan_returned').sum(:amount)
        
        # Get closing balance (last transaction of the month)
        last_transaction = Transaction.where('date <= ?', month_end)
                                     .order(date: :desc, id: :desc)
                                     .first
        
        closing_balance = last_transaction&.running_balance || 0.0
        
        @monthly_totals[month] = {
          month: month_start.strftime("%B %Y"),
          total_income: income,
          total_expense: expense,
          loan_taken: loan_taken,
          loan_returned: loan_returned,
          net_loan: loan_taken - loan_returned,
          closing_balance: closing_balance
        }
      end
      
      # Chart data
      @monthly_income_chart = Transaction.where('EXTRACT(YEAR FROM date) = ?', @year)
                                         .group_by_month(:date, format: "%b")
                                         .income
                                         .sum(:amount)
      
      @monthly_expense_chart = Transaction.where('EXTRACT(YEAR FROM date) = ?', @year)
                                          .group_by_month(:date, format: "%b")
                                          .expense
                                          .sum(:amount)
      
      @monthly_loan_chart = Transaction.where('EXTRACT(YEAR FROM date) = ?', @year)
                                       .group_by_month(:date, format: "%b")
                                       .group(:transaction_type)
                                       .sum(:amount)
    else
      # Single user view
      user = view_user || current_user
      
      @total_income = user.transactions.income.sum(:amount)
      @total_expense = user.transactions.expense.sum(:amount)
      @total_loan_taken = user.transactions.loan_taken.sum(:amount)
      @total_loan_returned = user.transactions.loan_returned.sum(:amount)
      @net_loan = @total_loan_taken - @total_loan_returned
      # Current holding = last transaction's running balance (includes all transactions including transfers)
      last_transaction = user.transactions.order(date: :desc, id: :desc).first
      @current_holding = last_transaction ? last_transaction.running_balance : 0.0
      
      # Monthly breakdown
      @year = params[:year] || Date.today.year
      @year = @year.to_i
      
      # Monthly summaries
      @monthly_totals = {}
      (1..12).each do |month|
        month_start = Date.new(@year, month, 1)
        month_end = month_start.end_of_month
        
        income = user.transactions.where(date: month_start..month_end, transaction_type: 'income').sum(:amount)
        expense = user.transactions.where(date: month_start..month_end, transaction_type: 'expense').sum(:amount)
        loan_taken = user.transactions.where(date: month_start..month_end, transaction_type: 'loan_taken').sum(:amount)
        loan_returned = user.transactions.where(date: month_start..month_end, transaction_type: 'loan_returned').sum(:amount)
        
        # Get closing balance (last transaction of the month)
        last_transaction = user.transactions.where('date <= ?', month_end)
                               .order(date: :desc, id: :desc)
                               .first
        
        closing_balance = last_transaction&.running_balance || 0.0
        
        @monthly_totals[month] = {
          month: month_start.strftime("%B %Y"),
          total_income: income,
          total_expense: expense,
          loan_taken: loan_taken,
          loan_returned: loan_returned,
          net_loan: loan_taken - loan_returned,
          closing_balance: closing_balance
        }
      end
      
      # Chart data
      @monthly_income_chart = user.transactions.where('EXTRACT(YEAR FROM date) = ?', @year)
                                   .group_by_month(:date, format: "%b")
                                   .income
                                   .sum(:amount)
      
      @monthly_expense_chart = user.transactions.where('EXTRACT(YEAR FROM date) = ?', @year)
                                    .group_by_month(:date, format: "%b")
                                    .expense
                                    .sum(:amount)
      
      @monthly_loan_chart = user.transactions.where('EXTRACT(YEAR FROM date) = ?', @year)
                                 .group_by_month(:date, format: "%b")
                                 .group(:transaction_type)
                                 .sum(:amount)
    end
    
    # Store view user for display
    @view_user = view_user
  end
  
  def export_csv
    @transactions = get_transactions_scope.includes(:user).order(date: :desc)
    include_user = current_user.admin? && admin_mode?
    
    send_data Transaction.to_csv(@transactions, include_user: include_user),
              filename: "ledger-report-#{Date.today}.csv",
              type: 'text/csv',
              disposition: 'attachment'
  end
  
  def export_pdf
    @year = params[:year] || Date.today.year
    view_user = get_view_user
    user = view_user || current_user
    
    @transactions = user.transactions.where('EXTRACT(YEAR FROM date) = ?', @year)
                        .order(date: :asc)
    
    respond_to do |format|
      format.pdf do
        pdf = ReportsPdf.new(@transactions, @year, user)
        send_data pdf.render,
                  filename: "ledger-report-#{@year}.pdf",
                  type: 'application/pdf',
                  disposition: 'inline'
      end
    end
  end
end

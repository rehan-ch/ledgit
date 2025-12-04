class DashboardController < ApplicationController
  def index
    # Determine which user's data to show
    # Check for user_id param or session preference
    user_id_param = params[:user_id] || session[:dashboard_user_id]
    
    if current_user.admin?
      if user_id_param.present? && user_id_param != 'all'
        @selected_user = User.find(user_id_param)
        @view_mode = 'user'
        session[:dashboard_user_id] = user_id_param
      else
        @selected_user = nil
        @view_mode = 'all'
        session[:dashboard_user_id] = 'all'
      end
    else
      @selected_user = current_user
      @view_mode = 'user'
    end
    
    # Get transactions based on view mode
    if @view_mode == 'all' && current_user.admin?
      # Aggregate view - all users
      @transactions = Transaction.includes(:user).recent.limit(10)
      
      # Calculate totals for all users
      @total_income = Transaction.income.sum(:amount)
      @total_expense = Transaction.expense.sum(:amount)
      @total_loan_taken = Transaction.loan_taken.sum(:amount)
      @total_loan_returned = Transaction.loan_returned.sum(:amount)
      @net_loan = @total_loan_taken - @total_loan_returned
      # For all users view, calculate net holding across all users
      # (sum of all users' last transaction balances)
      @current_holding = User.all.sum do |u|
        last_t = u.transactions.order(date: :desc, id: :desc).first
        last_t ? last_t.running_balance : 0.0
      end
      
      # Today's transactions
      today = Date.today
      @today_income = Transaction.where(date: today, transaction_type: 'income').sum(:amount)
      @today_expense = Transaction.where(date: today, transaction_type: 'expense').sum(:amount)
      @today_transactions_count = Transaction.where(date: today).count
      
      # This month vs last month
      this_month_start = Date.today.beginning_of_month
      this_month_end = Date.today.end_of_month
      last_month_start = (Date.today - 1.month).beginning_of_month
      last_month_end = (Date.today - 1.month).end_of_month
      
      @this_month_income = Transaction.where(date: this_month_start..this_month_end, transaction_type: 'income').sum(:amount)
      @this_month_expense = Transaction.where(date: this_month_start..this_month_end, transaction_type: 'expense').sum(:amount)
      
      @last_month_income = Transaction.where(date: last_month_start..last_month_end, transaction_type: 'income').sum(:amount)
      @last_month_expense = Transaction.where(date: last_month_start..last_month_end, transaction_type: 'expense').sum(:amount)
      
      # Transaction type breakdown
      @transaction_type_counts = {
        income: Transaction.income.count,
        expense: Transaction.expense.count,
        loan_taken: Transaction.loan_taken.count,
        loan_returned: Transaction.loan_returned.count
      }
      
      # Monthly data for charts
      @monthly_income = Transaction.group_by_month(:date, format: "%b %Y").income.sum(:amount)
      @monthly_expense = Transaction.group_by_month(:date, format: "%b %Y").expense.sum(:amount)
      @monthly_loan_taken = Transaction.group_by_month(:date, format: "%b %Y").loan_taken.sum(:amount)
      @monthly_loan_returned = Transaction.group_by_month(:date, format: "%b %Y").loan_returned.sum(:amount)
      
      # Top expenses (last 30 days)
      @top_expenses = Transaction.where(transaction_type: 'expense')
                                 .where('date >= ?', 30.days.ago)
                                 .order(amount: :desc)
                                 .limit(5)
    else
      # Single user view
      user = @selected_user || current_user
      @transactions = user.transactions.recent.limit(10)
      
      # Calculate totals
      @total_income = user.transactions.income.sum(:amount)
      @total_expense = user.transactions.expense.sum(:amount)
      @total_loan_taken = user.transactions.loan_taken.sum(:amount)
      @total_loan_returned = user.transactions.loan_returned.sum(:amount)
      @net_loan = @total_loan_taken - @total_loan_returned
      # Current holding = last transaction's running balance (includes all transactions including transfers)
      last_transaction = user.transactions.order(date: :desc, id: :desc).first
      @current_holding = last_transaction ? last_transaction.running_balance : 0.0
      
      # Today's transactions
      today = Date.today
      @today_income = user.transactions.where(date: today, transaction_type: 'income').sum(:amount)
      @today_expense = user.transactions.where(date: today, transaction_type: 'expense').sum(:amount)
      @today_transactions_count = user.transactions.where(date: today).count
      
      # This month vs last month
      this_month_start = Date.today.beginning_of_month
      this_month_end = Date.today.end_of_month
      last_month_start = (Date.today - 1.month).beginning_of_month
      last_month_end = (Date.today - 1.month).end_of_month
      
      @this_month_income = user.transactions.where(date: this_month_start..this_month_end, transaction_type: 'income').sum(:amount)
      @this_month_expense = user.transactions.where(date: this_month_start..this_month_end, transaction_type: 'expense').sum(:amount)
      
      @last_month_income = user.transactions.where(date: last_month_start..last_month_end, transaction_type: 'income').sum(:amount)
      @last_month_expense = user.transactions.where(date: last_month_start..last_month_end, transaction_type: 'expense').sum(:amount)
      
      # Transaction type breakdown
      @transaction_type_counts = {
        income: user.transactions.income.count,
        expense: user.transactions.expense.count,
        loan_taken: user.transactions.loan_taken.count,
        loan_returned: user.transactions.loan_returned.count
      }
      
      # Monthly data for charts
      @monthly_income = user.transactions.group_by_month(:date, format: "%b %Y").income.sum(:amount)
      @monthly_expense = user.transactions.group_by_month(:date, format: "%b %Y").expense.sum(:amount)
      @monthly_loan_taken = user.transactions.group_by_month(:date, format: "%b %Y").loan_taken.sum(:amount)
      @monthly_loan_returned = user.transactions.group_by_month(:date, format: "%b %Y").loan_returned.sum(:amount)
      
      # Top expenses (last 30 days)
      @top_expenses = user.transactions.where(transaction_type: 'expense')
                           .where('date >= ?', 30.days.ago)
                           .order(amount: :desc)
                           .limit(5)
    end
    
    # Admin statistics (always shown for admins)
    if current_user.admin?
      @total_users = User.count
      @total_transactions = Transaction.count
      @all_users = User.order(:name)
      @system_total_income = Transaction.income.sum(:amount)
      @system_total_expense = Transaction.expense.sum(:amount)
    end
  end
  
  def toggle_mode
    if current_user.admin?
      current_mode = session[:dashboard_user_id] || 'all'
      session[:dashboard_user_id] = current_mode == 'all' ? current_user.id.to_s : 'all'
    end
    redirect_to dashboard_path
  end
end

class DashboardController < ApplicationController
  def index
    # Determine which user's data to show
    @selected_user = if current_user.admin? && params[:user_id].present?
                       User.find(params[:user_id])
                     else
                       current_user
                     end
    
    @transactions = @selected_user.transactions.recent.limit(10)
    
    # Calculate totals
    @total_income = @selected_user.transactions.income.sum(:amount)
    @total_expense = @selected_user.transactions.expense.sum(:amount)
    @total_loan_taken = @selected_user.transactions.loan_taken.sum(:amount)
    @total_loan_returned = @selected_user.transactions.loan_returned.sum(:amount)
    @net_loan = @total_loan_taken - @total_loan_returned
    @current_holding = @total_income - @total_expense - @net_loan
    
    # Today's transactions
    today = Date.today
    @today_income = @selected_user.transactions.where(date: today, transaction_type: 'income').sum(:amount)
    @today_expense = @selected_user.transactions.where(date: today, transaction_type: 'expense').sum(:amount)
    @today_transactions_count = @selected_user.transactions.where(date: today).count
    
    # This month vs last month
    this_month_start = Date.today.beginning_of_month
    this_month_end = Date.today.end_of_month
    last_month_start = (Date.today - 1.month).beginning_of_month
    last_month_end = (Date.today - 1.month).end_of_month
    
    @this_month_income = @selected_user.transactions
                                        .where(date: this_month_start..this_month_end, transaction_type: 'income')
                                        .sum(:amount)
    @this_month_expense = @selected_user.transactions
                                         .where(date: this_month_start..this_month_end, transaction_type: 'expense')
                                         .sum(:amount)
    
    @last_month_income = @selected_user.transactions
                                       .where(date: last_month_start..last_month_end, transaction_type: 'income')
                                       .sum(:amount)
    @last_month_expense = @selected_user.transactions
                                         .where(date: last_month_start..last_month_end, transaction_type: 'expense')
                                         .sum(:amount)
    
    # Transaction type breakdown
    @transaction_type_counts = {
      income: @selected_user.transactions.income.count,
      expense: @selected_user.transactions.expense.count,
      loan_taken: @selected_user.transactions.loan_taken.count,
      loan_returned: @selected_user.transactions.loan_returned.count
    }
    
    # Monthly data for charts
    @monthly_income = @selected_user.transactions
                                    .group_by_month(:date, format: "%b %Y")
                                    .income
                                    .sum(:amount)
    
    @monthly_expense = @selected_user.transactions
                                     .group_by_month(:date, format: "%b %Y")
                                     .expense
                                     .sum(:amount)
    
    @monthly_loan_taken = @selected_user.transactions
                                       .group_by_month(:date, format: "%b %Y")
                                       .loan_taken
                                       .sum(:amount)
    
    @monthly_loan_returned = @selected_user.transactions
                                            .group_by_month(:date, format: "%b %Y")
                                            .loan_returned
                                            .sum(:amount)
    
    # Top expenses (last 30 days)
    @top_expenses = @selected_user.transactions
                                  .where(transaction_type: 'expense')
                                  .where('date >= ?', 30.days.ago)
                                  .order(amount: :desc)
                                  .limit(5)
    
    # Admin statistics
    if current_user.admin?
      @total_users = User.count
      @total_transactions = Transaction.count
      @all_users = User.order(:name)
      @system_total_income = Transaction.income.sum(:amount)
      @system_total_expense = Transaction.expense.sum(:amount)
    end
  end
end

class ReportsController < ApplicationController
  def index
    # Calculate user totals
    @total_income = current_user.transactions.income.sum(:amount)
    @total_expense = current_user.transactions.expense.sum(:amount)
    @total_loan_taken = current_user.transactions.loan_taken.sum(:amount)
    @total_loan_returned = current_user.transactions.loan_returned.sum(:amount)
    @net_loan = @total_loan_taken - @total_loan_returned
    @current_holding = @total_income - @total_expense - @net_loan
    
    # Monthly breakdown
    @year = params[:year] || Date.today.year
    @year = @year.to_i
    
    # Monthly summaries
    @monthly_totals = {}
    (1..12).each do |month|
      month_start = Date.new(@year, month, 1)
      month_end = month_start.end_of_month
      
      income = current_user.transactions
                           .where(date: month_start..month_end, transaction_type: 'income')
                           .sum(:amount)
      
      expense = current_user.transactions
                            .where(date: month_start..month_end, transaction_type: 'expense')
                            .sum(:amount)
      
      loan_taken = current_user.transactions
                               .where(date: month_start..month_end, transaction_type: 'loan_taken')
                               .sum(:amount)
      
      loan_returned = current_user.transactions
                                  .where(date: month_start..month_end, transaction_type: 'loan_returned')
                                  .sum(:amount)
      
      # Get closing balance (last transaction of the month)
      last_transaction = current_user.transactions
                                     .where('date <= ?', month_end)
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
    @monthly_income_chart = current_user.transactions
                                         .where('EXTRACT(YEAR FROM date) = ?', @year)
                                         .group_by_month(:date, format: "%b")
                                         .income
                                         .sum(:amount)
    
    @monthly_expense_chart = current_user.transactions
                                          .where('EXTRACT(YEAR FROM date) = ?', @year)
                                          .group_by_month(:date, format: "%b")
                                          .expense
                                          .sum(:amount)
    
    @monthly_loan_chart = current_user.transactions
                                      .where('EXTRACT(YEAR FROM date) = ?', @year)
                                      .group_by_month(:date, format: "%b")
                                      .group(:transaction_type)
                                      .sum(:amount)
  end
  
  def export_csv
    @transactions = current_user.transactions.order(date: :desc)
    
    respond_to do |format|
      format.csv do
        send_data Transaction.to_csv(@transactions),
                  filename: "ledger-report-#{Date.today}.csv",
                  type: 'text/csv'
      end
    end
  end
  
  def export_pdf
    @year = params[:year] || Date.today.year
    @transactions = current_user.transactions
                                .where('EXTRACT(YEAR FROM date) = ?', @year)
                                .order(date: :asc)
    
    respond_to do |format|
      format.pdf do
        pdf = ReportsPdf.new(@transactions, @year, current_user)
        send_data pdf.render,
                  filename: "ledger-report-#{@year}.pdf",
                  type: 'application/pdf',
                  disposition: 'inline'
      end
    end
  end
end

require 'prawn'
require 'prawn/table'

class ReportsPdf < Prawn::Document
  def initialize(transactions, year, user)
    super(page_size: 'A4', margin: [40, 40, 40, 40])
    
    @transactions = transactions
    @year = year
    @user = user
    
    header
    summary
    transactions_table
    footer
  end
  
  private
  
  def header
    text "Ledger Management System - Annual Report", size: 20, style: :bold, align: :center
    text "Year: #{@year}", size: 14, align: :center
    text "Generated on: #{Date.today.strftime('%B %d, %Y')}", size: 10, align: :center
    text "User: #{@user.name}", size: 10, align: :center
    move_down 20
  end
  
  def summary
    total_income = @transactions.income.sum(:amount)
    total_expense = @transactions.expense.sum(:amount)
    total_loan_taken = @transactions.loan_taken.sum(:amount)
    total_loan_returned = @transactions.loan_returned.sum(:amount)
    net_loan = total_loan_taken - total_loan_returned
    current_holding = total_income - total_expense - net_loan
    
    data = [
      ['Total Income', number_to_currency(total_income)],
      ['Total Expense', number_to_currency(total_expense)],
      ['Loan Taken', number_to_currency(total_loan_taken)],
      ['Loan Returned', number_to_currency(total_loan_returned)],
      ['Net Loan', number_to_currency(net_loan)],
      ['Current Holding', number_to_currency(current_holding)]
    ]
    
    table(data, header: true, width: bounds.width) do
      row(0).font_style = :bold
      row(0).background_color = 'E8E8E8'
      columns(0..1).align = :center
    end
    
    move_down 20
  end
  
  def transactions_table
    text "Transaction Details", size: 14, style: :bold
    move_down 10
    
    data = [['Date', 'Type', 'Amount', 'Description', 'Balance']]
    
    @transactions.each do |transaction|
      data << [
        transaction.date.strftime('%Y-%m-%d'),
        transaction.transaction_type.humanize,
        number_to_currency(transaction.amount),
        transaction.description&.truncate(40) || '',
        number_to_currency(transaction.running_balance)
      ]
    end
    
    table(data, header: true, width: bounds.width, row_colors: ['FFFFFF', 'F0F0F0']) do
      row(0).font_style = :bold
      row(0).background_color = 'E8E8E8'
      columns(0..4).align = :center
    end
  end
  
  def footer
    number_pages "Page <page> of <total>", {
      start_count_at: 1,
      page_filter: :all,
      at: [bounds.right - 150, 0],
      align: :right,
      size: 9
    }
  end
  
  def number_to_currency(amount)
    "Rs #{amount.to_f.round(2)}"
  end
end


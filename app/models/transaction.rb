class Transaction < ApplicationRecord
  belongs_to :user
  
  validates :date, presence: true
  validates :transaction_type, presence: true, inclusion: { in: %w[income expense loan_taken loan_returned] }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :running_balance, presence: true
  
  scope :income, -> { where(transaction_type: 'income') }
  scope :expense, -> { where(transaction_type: 'expense') }
  scope :loan_taken, -> { where(transaction_type: 'loan_taken') }
  scope :loan_returned, -> { where(transaction_type: 'loan_returned') }
  scope :by_date_range, ->(start_date, end_date) { where(date: start_date..end_date) }
  scope :recent, -> { order(date: :desc, created_at: :desc) }
  
  # Calculate running balance before save
  before_validation :calculate_running_balance, on: :create
  
  # Calculate running balance based on previous transactions
  def calculate_running_balance
    return if date.blank? || amount.blank?
    
    # Get user_id from association or Current
    transaction_user_id = self.user_id || Current.user&.id
    return unless transaction_user_id
    
    previous_balance = Transaction.where(user_id: transaction_user_id)
                                  .where('date < ? OR (date = ? AND id < ?)', 
                                        date, date, id || 0)
                                  .order(date: :desc, id: :desc)
                                  .limit(1)
                                  .pluck(:running_balance)
                                  .first || 0.0
    
    self.running_balance = case transaction_type
                           when 'income'
                             previous_balance + amount
                           when 'expense'
                             previous_balance - amount
                           when 'loan_taken'
                             previous_balance + amount  # Loan taken increases your balance
                           when 'loan_returned'
                             previous_balance - amount   # Loan returned decreases your balance
                           else
                             previous_balance
                           end
  end
  
  # Recalculate all running balances (for data integrity)
  def self.recalculate_all_balances!
    Transaction.order(:date, :id).each do |transaction|
      transaction.calculate_running_balance
      transaction.save(validate: false)
    end
  end
  
  # CSV Export
  def self.to_csv(transactions, include_user: false)
    require 'csv'
    
    CSV.generate(headers: true) do |csv|
      headers = ['Date', 'Type', 'Amount', 'Description', 'Running Balance']
      headers.insert(4, 'User Name', 'User Email') if include_user
      csv << headers
      
      transactions.each do |transaction|
        row = [
          transaction.date,
          transaction.transaction_type.humanize,
          transaction.amount,
          transaction.description
        ]
        row += [transaction.user.name, transaction.user.email] if include_user
        row << transaction.running_balance
        csv << row
      end
    end
  end
  
  # CSV Import
  def self.import_from_csv(file, user)
    require 'csv'
    count = 0
    
    CSV.foreach(file.path, headers: true) do |row|
      transaction = new(
        date: Date.parse(row['Date']),
        transaction_type: row['Type'].downcase.gsub(' ', '_'),
        amount: row['Amount'].to_f,
        description: row['Description'],
        user: user
      )
      
      if transaction.save
        count += 1
      end
    end
    
    # Recalculate all balances after import
    Transaction.recalculate_all_balances!
    
    count
  rescue => e
    Rails.logger.error "CSV Import Error: #{e.message}"
    0
  end
end

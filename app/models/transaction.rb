class Transaction < ApplicationRecord
  belongs_to :user
  belongs_to :recipient_user, class_name: 'User', optional: true
  
  validates :date, presence: true
  validates :transaction_type, presence: true, inclusion: { in: %w[income expense loan_taken loan_returned transfer] }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :running_balance, presence: true
  # For transfers: recipient_user_id is required and must be different from user_id for sender
  # For receiver transfers, recipient_user_id points back to sender
  validate :recipient_validation_for_transfer, if: -> { transaction_type == 'transfer' }
  
  scope :income, -> { where(transaction_type: 'income') }
  scope :expense, -> { where(transaction_type: 'expense') }
  scope :loan_taken, -> { where(transaction_type: 'loan_taken') }
  scope :loan_returned, -> { where(transaction_type: 'loan_returned') }
  scope :transfer, -> { where(transaction_type: 'transfer') }
  scope :by_date_range, ->(start_date, end_date) { where(date: start_date..end_date) }
  scope :recent, -> { order(date: :desc, created_at: :desc) }
  
  # Calculate running balance before save
  before_validation :calculate_running_balance, on: :create
  
  # Calculate running balance based on previous transactions
  # Public to allow recalculation from services (e.g., ExcelImportService)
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
                           when 'transfer'
                             # For transfers: recipient_user_id indicates who the money is going TO
                             # If this user's ID matches recipient_user_id, they are receiving (increase)
                             # Otherwise, this user is sending (decrease)
                             if recipient_user_id == transaction_user_id
                               previous_balance + amount  # Receiving transfer increases balance
                             else
                               previous_balance - amount  # Sending transfer decreases balance
                             end
                           else
                             previous_balance
                           end
  end
  
  private
  
  def recipient_validation_for_transfer
    if recipient_user_id.blank?
      errors.add(:recipient_user_id, "is required for transfers")
    end
    # Note: recipient_user_id can equal user_id for receiver transactions (incoming transfers)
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

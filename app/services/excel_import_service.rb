require 'roo'

class ExcelImportService
  attr_reader :errors, :imported_count

  def initialize
    @errors = []
    @imported_count = 0
  end

  def import(file_path, users_by_email = {})
    @errors = []
    @imported_count = 0

    begin
      unless File.exist?(file_path)
        return { success: false, errors: ["File not found: #{file_path}"] }
      end

      spreadsheet = open_spreadsheet(file_path)
      return { success: false, errors: ['Unable to open spreadsheet. Please ensure the file is a valid .xlsx or .csv file.'] } unless spreadsheet

      # Extract transactions with user email column
      transactions = extract_transactions_with_user(spreadsheet, users_by_email)
      if transactions.empty?
        @errors << 'No transactions found in spreadsheet. Please check that the file contains date, income, expense, description, and user email columns.'
        return { success: false, errors: @errors }
      end

      # Import transactions
      import_transactions(transactions)

      {
        success: @errors.empty?,
        imported_count: @imported_count,
        errors: @errors
      }
    rescue => e
      error_message = "Import failed: #{e.message}"
      Rails.logger.error "#{error_message}\n#{e.backtrace.first(10).join("\n")}"
      {
        success: false,
        errors: [error_message]
      }
    end
  end

  private

  def open_spreadsheet(file_path)
    case File.extname(file_path).downcase
    when '.xlsx'
      Roo::Excelx.new(file_path)
    when '.csv'
      Roo::CSV.new(file_path)
    else
      nil
    end
  end

  def extract_transactions_with_user(spreadsheet, users_by_email)
    transactions = []
    
    # Find header row - look for common headers
    header_row = find_header_row(spreadsheet, ['Date', 'Income', 'Expense', 'User Email', 'User', 'Email'])
    return transactions if header_row.nil?

    # Determine column positions from header
    columns = determine_columns(spreadsheet, header_row)
    return transactions if columns[:date].nil?

    start_row = header_row + 1
    last_row = spreadsheet.last_row || 1000
    
    (start_row..last_row).each do |row|
      begin
        date_value = spreadsheet.cell(row, columns[:date])
        income = parse_amount(spreadsheet.cell(row, columns[:income])) if columns[:income]
        expense = parse_amount(spreadsheet.cell(row, columns[:expense])) if columns[:expense]
        description = spreadsheet.cell(row, columns[:description])&.to_s&.strip if columns[:description]
        user_email = spreadsheet.cell(row, columns[:user_email])&.to_s&.strip if columns[:user_email]
        
        # Skip if no date
        next if date_value.blank?
        
        # Skip if both income and expense are empty
        next if income.nil? && expense.nil?
        next if income == 0 && expense == 0

        date = parse_date(date_value)
        unless date
          @errors << "Could not parse date: #{date_value} in row #{row}"
          next
        end

        # Find user by email
        user = find_user_by_email(user_email, users_by_email) || User.find_or_create_by!(email: "admin@ledgit.com") 
        unless user
          @errors << "User not found for email: #{user_email} in row #{row}. Transaction skipped."
          next
        end

        # Create transaction for income
        if income && income > 0
          transactions << {
            date: date,
            transaction_type: 'income',
            amount: income,
            description: description || 'Imported income',
            user: user
          }
        end

        # Create transaction for expense
        if expense && expense > 0
          # Handle "Opening Balance" as a special case
          if description&.downcase&.include?('opening balance')
            next
          end
          
          transactions << {
            date: date,
            transaction_type: 'expense',
            amount: expense,
            description: description || 'Imported expense',
            user: user
          }
        end
      rescue => e
        @errors << "Error processing row #{row}: #{e.message}"
        next
      end
    end

    transactions
  end

  def find_header_row(spreadsheet, search_terms)
    last_row = spreadsheet.last_row || 50
    (1..[last_row, 50].min).each do |row|
      begin
        # Check multiple columns for header terms
        (1..10).each do |col|
          cell_value = spreadsheet.cell(row, col)&.to_s&.strip
          if cell_value.present?
            search_terms.each do |term|
              return row if cell_value.downcase.include?(term.downcase)
            end
          end
        end
      rescue
        next
      end
    end
    nil
  end

  def determine_columns(spreadsheet, header_row)
    columns = {}
    
    # Search for column headers
    (1..20).each do |col|
      begin
        header = spreadsheet.cell(header_row, col)&.to_s&.strip&.downcase
        next if header.blank?
        
        if header.include?('date')
          columns[:date] = col
        elsif header.include?('income')
          columns[:income] = col
        elsif header.include?('expense')
          columns[:expense] = col
        elsif header.include?('description')
          columns[:description] = col
        elsif (header.include?('user') && header.include?('email')) || header.include?('user email')
          columns[:user_email] = col
        elsif header.include?('email') && columns[:user_email].nil?
          columns[:user_email] = col
        end
      rescue
        next
      end
    end

    # Default column positions if not found (A=1, B=2, C=3, D=4, E=5)
    columns[:date] ||= 1
    columns[:income] ||= 2
    columns[:expense] ||= 3
    columns[:description] ||= 4
    columns[:user_email] ||= 5

    columns
  end

  def find_user_by_email(email, users_by_email)
    return nil if email.blank?
    
    email = email.strip.downcase
    
    # Try exact match
    return users_by_email[email] if users_by_email[email]
    
    # Try case-insensitive match
    users_by_email.each do |key, user|
      return user if key.to_s.downcase == email
    end
    
    nil
  end

  def import_transactions(transactions)
    # Group by date to maintain chronological order
    transactions_by_date = transactions.group_by { |t| t[:date] }
    
    transactions_by_date.each do |date, date_transactions|
      date_transactions.each do |transaction_data|
        transaction = Transaction.new(
          date: transaction_data[:date],
          transaction_type: transaction_data[:transaction_type],
          amount: transaction_data[:amount],
          description: transaction_data[:description],
          user: transaction_data[:user]
        )

        if transaction.save
          @imported_count += 1
        else
          @errors << "Failed to save transaction for #{transaction_data[:user].email}: #{transaction.errors.full_messages.join(', ')}"
        end
      end
    end

    # Recalculate balances for all affected users
    affected_users = transactions.map { |t| t[:user] }.uniq
    affected_users.each do |user|
      recalculate_user_balances(user)
    end
  end

  def recalculate_user_balances(user)
    # Recalculate balances in order
    Transaction.where(user: user).order(:date, :id).each do |transaction|
      transaction.calculate_running_balance
      transaction.save(validate: false)
    end
  end

  def parse_date(date_value)
    return nil if date_value.blank?

    # Handle Excel date numbers
    if date_value.is_a?(Numeric)
      # Excel stores dates as numbers (days since 1900-01-01)
      begin
        Date.new(1899, 12, 30) + date_value.to_i
      rescue
        nil
      end
    # Handle string dates like "Nov-2024", "1-Nov-2024", or "2024-11-01"
    elsif date_value.is_a?(String)
      # Try parsing various formats
      date_str = date_value.to_s.strip
      
      # Handle ISO format "2024-11-01" or "2024/11/01"
      if date_str.match?(/^\d{4}[-\/]\d{1,2}[-\/]\d{1,2}$/)
        begin
          return Date.parse(date_str.gsub('/', '-'))
        rescue
          # Try parsing with different separators
          begin
            parts = date_str.split(/[-\/]/)
            return Date.new(parts[0].to_i, parts[1].to_i, parts[2].to_i) if parts.length == 3
          rescue
            nil
          end
        end
      end
      
      # Handle "Nov-2024" format (month-year only)
      if date_str.match?(/^[A-Za-z]{3}-\d{4}$/)
        month_name, year = date_str.split('-')
        month = Date::MONTHNAMES.index(month_name.capitalize) || Date::ABBR_MONTHNAMES.index(month_name.capitalize)
        return Date.new(year.to_i, month, 1) if month
      end
      
      # Handle "1-Nov-2024" or "1/Nov/2024" format
      begin
        Date.parse(date_str)
      rescue
        nil
      end
    else
      nil
    end
  end

  def parse_amount(value)
    return nil if value.blank?
    return 0 if value.to_s.strip == '0' || value.to_s.strip == ''
    
    # Handle numeric values
    if value.is_a?(Numeric)
      value.to_f
    # Handle string values with currency symbols or commas
    elsif value.is_a?(String)
      value.gsub(/[Rs₹,\s]/, '').to_f
    else
      nil
    end
  end
end

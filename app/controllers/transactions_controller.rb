class TransactionsController < ApplicationController
  before_action :set_transaction, only: [:show, :edit, :update, :destroy]
  
  def index
    # Use scope based on admin mode
    @transactions = get_transactions_scope.includes(:user)
    
    # Filters
    @transactions = @transactions.where(transaction_type: params[:type]) if params[:type].present?
    
    if params[:start_date].present? && params[:end_date].present?
      @transactions = @transactions.by_date_range(
        Date.parse(params[:start_date]),
        Date.parse(params[:end_date])
      )
    end
    
    # Search
    if params[:search].present?
      @transactions = @transactions.where(
        "description ILIKE ? OR amount::text ILIKE ?",
        "%#{params[:search]}%",
        "%#{params[:search]}%"
      )
    end
    
    # Calculate summary statistics from filtered transactions (before pagination)
    @filtered_transactions = @transactions
    @total_income = @filtered_transactions.income.sum(:amount)
    @total_expense = @filtered_transactions.expense.sum(:amount)
    @total_loan_taken = @filtered_transactions.loan_taken.sum(:amount)
    @total_loan_returned = @filtered_transactions.loan_returned.sum(:amount)
    @net_loan = @total_loan_taken - @total_loan_returned
    # Current holding = last transaction's running balance (includes all transactions including transfers)
    # For filtered view, use the last transaction's balance from the filtered set
    last_transaction = @filtered_transactions.order(date: :desc, id: :desc).first
    @current_holding = last_transaction ? last_transaction.running_balance : (@total_income - @total_expense - @net_loan)
    @total_count = @filtered_transactions.count
    
    # Pagination
    @transactions = @transactions.order(date: :desc, created_at: :desc)
                                  .page(params[:page])
                                  .per(25)
  end

  def show
  end

  def new
    # In admin mode, admins can create for any user. In user mode, only for themselves.
    if current_user.admin? && admin_mode?
      @transaction = Transaction.new(date: Date.today)
      @users = User.order(:name)
      @recipient_users = User.order(:name)
    else
      @transaction = current_user.transactions.build(date: Date.today)
      @users = [current_user]
      @recipient_users = User.where.not(id: current_user.id).order(:name)
    end
  end

  def create
    # Determine which user this transaction belongs to
    if current_user.admin? && admin_mode? && transaction_params[:user_id].present?
      user = User.find(transaction_params[:user_id])
    else
      user = current_user
    end
    
    # Handle transfer transactions specially - create two transactions
    if transaction_params[:transaction_type] == 'transfer'
      recipient = User.find(transaction_params[:recipient_user_id])
      
      # Create sender transaction (debit)
      sender_transaction = user.transactions.build(
        date: transaction_params[:date],
        transaction_type: 'transfer',
        amount: transaction_params[:amount],
        description: "Transfer to #{recipient.name}: #{transaction_params[:description]}",
        recipient_user: recipient
      )
      
      # Create receiver transaction (transfer that increases balance)
      # Set recipient_user_id to receiver's own ID to mark it as incoming transfer
      receiver_transaction = recipient.transactions.build(
        date: transaction_params[:date],
        transaction_type: 'transfer',
        amount: transaction_params[:amount],
        description: "Transfer from #{user.name}: #{transaction_params[:description]}",
        recipient_user: recipient  # Set to recipient's own ID to mark as incoming (recipient_user_id == user_id)
      )
      
      Transaction.transaction do
        if sender_transaction.save && receiver_transaction.save
          # Recalculate balances for both users after transfer
          Transaction.recalculate_all_balances!
          redirect_to transactions_path, notice: 'Transfer was successfully created.'
        else
          @transaction = sender_transaction
          @users = current_user.admin? && admin_mode? ? User.order(:name) : [current_user]
          @recipient_users = User.where.not(id: user.id).order(:name)
          @errors = sender_transaction.errors.full_messages + receiver_transaction.errors.full_messages
          render :new, status: :unprocessable_entity
        end
      end
    else
      @transaction = user.transactions.build(transaction_params.except(:user_id))
      
      if @transaction.save
        redirect_to transactions_path, notice: 'Transaction was successfully created.'
      else
        @users = current_user.admin? && admin_mode? ? User.order(:name) : [current_user]
        @recipient_users = User.where.not(id: user.id).order(:name) if transaction_params[:transaction_type] == 'transfer'
        render :new, status: :unprocessable_entity
      end
    end
  end

  def edit
    # In admin mode, can edit any transaction. In user mode, only own.
    if current_user.admin? && admin_mode?
      @users = User.order(:name)
      @recipient_users = User.order(:name)
    else
      @users = [@transaction.user]
      @recipient_users = User.where.not(id: @transaction.user_id).order(:name)
    end
  end

  def update
    # Handle user change for admins in admin mode
    if current_user.admin? && admin_mode? && transaction_params[:user_id].present?
      new_user = User.find(transaction_params[:user_id])
      @transaction.user = new_user if @transaction.user_id != new_user.id
    end
    
    if @transaction.update(transaction_params.except(:user_id))
      # Recalculate running balances after update
      Transaction.recalculate_all_balances!
      redirect_to @transaction, notice: 'Transaction was successfully updated.'
    else
      @users = current_user.admin? && admin_mode? ? User.order(:name) : [@transaction.user]
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @transaction.destroy
    # Recalculate running balances after deletion
    Transaction.recalculate_all_balances!
    redirect_to transactions_path, notice: 'Transaction was successfully deleted.'
  end
  
  def import
  end
  
  def upload
    if params[:file].present?
      import_count = Transaction.import_from_csv(params[:file], current_user)
      redirect_to transactions_path, notice: "#{import_count} transactions imported successfully."
    else
      redirect_to import_transactions_path, alert: 'Please select a file to import.'
    end
  end
  
  def export
    @transactions = get_transactions_scope.includes(:user).order(date: :desc)
    include_user = current_user.admin? && admin_mode?
    
    send_data Transaction.to_csv(@transactions, include_user: include_user),
              filename: "transactions-#{Date.today}.csv",
              type: 'text/csv',
              disposition: 'attachment'
  end

  def excel_import
    # Get all users for reference
    @users = User.all.order(:name)
    @users_by_email = @users.index_by { |u| u.email.downcase }
  end

  def excel_upload
    unless params[:file].present?
      redirect_to excel_import_transactions_path, alert: 'Please select a file to import.'
      return
    end

    # Get all users indexed by email (case-insensitive)
    users = User.all
    users_by_email = users.index_by { |u| u.email.downcase }

    if users.empty?
      redirect_to excel_import_transactions_path, 
                  alert: 'No users found in database. Please create users first.'
      return
    end

    # Use the tempfile that Rails already provides
    uploaded_file = params[:file]
    file_path = uploaded_file.tempfile.path

    begin
      # Import using the service
      service = ExcelImportService.new
      result = service.import(file_path, users_by_email)

      if result[:success]
        notice_msg = "Successfully imported #{result[:imported_count]} transactions."
        if result[:errors].any?
          # Log detailed errors but show concise message
          Rails.logger.warn "Excel import warnings: #{result[:errors].join('; ')}"
          notice_msg += " Some warnings occurred (check logs for details)."
        end
        redirect_to transactions_path, notice: notice_msg
      else
        # Log full errors but show concise message to avoid cookie overflow
        Rails.logger.error "Excel import failed: #{result[:errors].join('; ')}"
        error_msg = result[:errors].first(3).join('; ') # Only show first 3 errors
        error_msg += " (see logs for full details)" if result[:errors].count > 3
        redirect_to excel_import_transactions_path, alert: "Import failed: #{error_msg}"
      end
    rescue => e
      Rails.logger.error "Excel import error: #{e.message}\n#{e.backtrace.first(10).join("\n")}"
      redirect_to excel_import_transactions_path, 
                  alert: "Import error: #{e.message}"
    end
  end
  
  private
  
  def set_transaction
    # In admin mode, can access any transaction. In user mode, only own.
    if current_user.admin? && admin_mode?
      @transaction = Transaction.find(params[:id])
    else
      @transaction = current_user.transactions.find(params[:id])
    end
  end
  
  def transaction_params
    permitted_params = [:date, :transaction_type, :amount, :description]
    permitted_params << :user_id if current_user.admin? && admin_mode?
    permitted_params << :recipient_user_id if params[:transaction][:transaction_type] == 'transfer'
    params.require(:transaction).permit(permitted_params)
  end
end

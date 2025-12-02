class TransactionsController < ApplicationController
  before_action :set_transaction, only: [:show, :edit, :update, :destroy]
  
  def index
    # Admins can see all transactions, regular users only their own
    @transactions = current_user.admin? ? Transaction.includes(:user) : current_user.transactions.includes(:user)
    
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
    
    # Pagination
    @transactions = @transactions.order(date: :desc, created_at: :desc)
                                  .page(params[:page])
                                  .per(25)
  end
  
  def show
  end
  
  def new
    @transaction = current_user.transactions.build(date: Date.today)
    @users = current_user.admin? ? User.order(:name) : [current_user]
  end
  
  def create
    # Determine which user this transaction belongs to
    user = if current_user.admin? && transaction_params[:user_id].present?
             User.find(transaction_params[:user_id])
           else
             current_user
           end
    
    @transaction = user.transactions.build(transaction_params.except(:user_id))
    
    if @transaction.save
      redirect_to transactions_path, notice: 'Transaction was successfully created.'
    else
      @users = current_user.admin? ? User.order(:name) : [current_user]
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
    @users = current_user.admin? ? User.order(:name) : [@transaction.user]
  end
  
  def update
    # Handle user change for admins
    if current_user.admin? && transaction_params[:user_id].present?
      new_user = User.find(transaction_params[:user_id])
      @transaction.user = new_user if @transaction.user_id != new_user.id
    end
    
    if @transaction.update(transaction_params.except(:user_id))
      # Recalculate running balances after update
      Transaction.recalculate_all_balances!
      redirect_to @transaction, notice: 'Transaction was successfully updated.'
    else
      @users = current_user.admin? ? User.order(:name) : [@transaction.user]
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
    @transactions = current_user.transactions.order(date: :desc)
    
    respond_to do |format|
      format.csv do
        send_data Transaction.to_csv(@transactions),
                  filename: "transactions-#{Date.today}.csv",
                  type: 'text/csv'
      end
    end
  end
  
  private
  
  def set_transaction
    # Admins can access any transaction, regular users only their own
    if current_user.admin?
      @transaction = Transaction.find(params[:id])
    else
      @transaction = current_user.transactions.find(params[:id])
    end
  end
  
  def transaction_params
    permitted_params = [:date, :transaction_type, :amount, :description]
    permitted_params << :user_id if current_user.admin?
    params.require(:transaction).permit(permitted_params)
  end
end

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes
  
  # Authentication (skip for Devise controllers)
  before_action :authenticate_user!, unless: :devise_controller?
  
  # Set current user for models
  before_action :set_current_user
  
  protected
  
  def set_current_user
    Current.user = current_user if user_signed_in?
  end
  
  # Redirect after sign in
  def after_sign_in_path_for(resource)
    dashboard_path
  end
  
  # Determine which transactions to show based on admin mode
  def get_transactions_scope
    if current_user.admin?
      current_mode = session[:dashboard_user_id] || 'all'
      if current_mode == 'all'
        Transaction.all
      else
        User.find(current_mode).transactions
      end
    else
      current_user.transactions
    end
  end
  
  # Get current view user (for reports and single user views)
  def get_view_user
    if current_user.admin?
      current_mode = session[:dashboard_user_id] || 'all'
      if current_mode == 'all'
        nil # Aggregate view
      else
        User.find(current_mode)
      end
    else
      current_user
    end
  end
  
  # Check if in admin mode (viewing all users)
  def admin_mode?
    current_user.admin? && (session[:dashboard_user_id] || 'all') == 'all'
  end
end

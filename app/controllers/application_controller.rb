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
end

Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: 'users/registrations',
    sessions: 'users/sessions'
  }
  
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # Authenticated routes
  authenticated :user do
    root "dashboard#index", as: :authenticated_root
  end
  
  # Unauthenticated root
  root "dashboard#index"
  
  # Dashboard
  get "dashboard", to: "dashboard#index"
  post "dashboard/toggle_mode", to: "dashboard#toggle_mode", as: :toggle_dashboard_mode
  
  # Transactions
  resources :transactions do
    collection do
      get :import
      post :upload
      get :export
      get :excel_import
      post :excel_upload
    end
  end
  
  # Reports
  resources :reports, only: [:index] do
    collection do
      get :export_csv
      get :export_pdf
    end
  end
end

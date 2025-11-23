Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  root "email_files#index"

  resources :email_files, only: [ :index, :show, :new, :create ] do
    collection do
      get :batch_new
      post :batch_create
    end
  end
  resources :customers, only: [ :index, :show ]
  resources :processing_logs, only: [ :index, :show ]
  resources :email_sources
end

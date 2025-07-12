Rails.application.routes.draw do
  root 'dashboard#index'
  
  resources :dashboard, only: [:index] do
    collection do
      match :run_analysis, via: [:get, :post]
      match :fetch_news, via: [:get, :post]
      match :fetch_economic_data, via: [:get, :post]
      match :run_forecasting, via: [:get, :post]
      get :job_metrics
    end
  end
  
  resources :articles, only: [:index, :show]
  
  # API routes
  namespace :api do
    namespace :v1 do
      resources :risk_scores, only: [:index, :show] do
        collection do
          get :latest
          get :trends
        end
      end
    end
  end
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by uptime monitors and load balancers.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end

Rails.application.routes.draw do
   get "test/index"
  get "up" => "rails/health#show", as: :rails_health_check

  # Main routes
  root "application#index"
  get "api/listings", to: "application#listings_api"
  get "api/config", to: "application#get_data"

  # JSON raw (debug)
  get "debug/listings", to: "application#listings_api"

  if Rails.env.development?
    require 'sidekiq/web'
    mount Sidekiq::Web => '/sidekiq'
  end
end

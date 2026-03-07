Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  resources :sites
  resources :moderatorships, only: [:create, :destroy]

  resources :forums do
    resources :topics do
      resources :posts
      resource :monitorship, only: [:create, :destroy]
    end
    resources :posts, only: [:index]
  end

  resources :posts, only: [:index] do
    collection { get :search }
  end

  resources :users do
    member do
      put :suspend
      put :unsuspend
      get :settings
      put :make_admin
      delete :purge
    end
    resources :posts, only: [:index]
  end

  get "/activate/:activation_code", to: "users#activate", as: :activate
  get "/signup", to: "users#new", as: :signup
  get "/login", to: "sessions#new", as: :login
  delete "/logout", to: "sessions#destroy", as: :logout
  get "/settings", to: "users#settings", as: :settings
  resource :session, only: [:new, :create, :destroy]
  get "users/:user_id/monitored(.:format)", to: "posts#monitored", as: :monitored_posts

  root "forums#index"
end

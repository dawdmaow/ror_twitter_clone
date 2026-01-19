Rails.application.routes.draw do
  root "tweets#index"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  get "signup", to: "registrations#new"
  post "signup", to: "registrations#create"

  resources :tweets, only: [ :index, :show, :create, :destroy ] do
    resources :tweets, only: [ :create ], as: "replies", controller: "tweets/tweets"
    resource :like, only: [ :create, :destroy ], module: :tweets
    resource :retweet, only: [ :create, :destroy ], module: :tweets
  end

  resources :users, only: [ :show ], param: :username, path: "" do
    member do
      post :follow
      delete :unfollow
    end
  end

  get "settings/profile", to: "profiles#edit"
  patch "settings/profile", to: "profiles#update"

  get "up" => "rails/health#show", as: :rails_health_check
end

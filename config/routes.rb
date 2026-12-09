Rails.application.routes.draw do
  root "static_pages#top"
  resources :exercises, only: [ :show ] do
    resource :bookmark, only: [ :create, :destroy ]
  end

  get "terms", to: "static_pages#terms"
  get "privacy", to: "static_pages#privacy"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"
  get "signup", to: "accounts#new"
  post "signup", to: "accounts#create"

  get "up" => "rails/health#show", as: :rails_health_check
end

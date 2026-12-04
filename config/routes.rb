Rails.application.routes.draw do
  root "static_pages#top"
  resources :exercises, only: [] do
    resource :saved_exercise, only: [ :create, :destroy ]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end

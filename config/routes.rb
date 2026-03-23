Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  resources :products
  get "cart", to: "carts#show"
  post "cart/add_item", to: "carts#add_item"
  post "cart/clear", to: "carts#clear_cart"
  delete "cart/remove_item", to: "carts#remove_item"
  post "cart/decrease_quantity", to: "carts#decrease_quantity"
  post "cart/increase_quantity", to: "carts#increase_quantity"

  # Defines the root path route ("/")
  root "products#index"
end

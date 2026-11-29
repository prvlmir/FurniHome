Rails.application.routes.draw do
  get "home/index"
  resource :session
  resources :passwords, param: :token
  resources :products, only: [:index, :show] do
    resources :reviews, only: [:create]
  end

  resources :reviews, only: [:destroy]

  resource :cart, only: [:show]
  resources :orders, only: [:index, :show, :new, :create]
  resources :cart_items, only: [:create, :update, :destroy]
  resource :profile, only: [:show, :edit, :update]
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  get "signup", to: "registrations#new"
  post "signup", to: "registrations#create"


  get "contact", to: "contacts#new"
  post "contact", to: "contacts#create"

  namespace :admin do
    resources :products, except: [:show]
    resources :orders, only: [:index, :show, :update]
    resources :contact_messages, only: [:index, :show, :update]
  end

  root "home#index"

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end

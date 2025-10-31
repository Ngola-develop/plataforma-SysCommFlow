# ===== ROUTES =====

# config/routes.rb
Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: 'users/registrations'
  }
  # Página inicial
  root 'home#index'

  # Rotas públicas
  get 'about', to: 'pages#about'
  get 'contact', to: 'pages#contact'

  # Área administrativa
  namespace :admin do
    root 'dashboard#index'
    resources :users
    resources :stores
  end

  # Área do proprietário da loja
  namespace :store_owner do
    root 'dashboard#index'
    resources :stores do
      resources :categories
      resources :products do
        resources :prices
      end
      resources :orders, only: [:index, :show, :update]
    end
  end

  # Lojas públicas (usando friendly_id)
  resources :stores, only: [:index, :show], param: :slug do
    member do
      get :products
      get :contact
    end
    resources :products, only: [:show]
  end

  # Carrinho - rotas flexíveis para aceitar com e sem ID
  get '/cart', to: 'carts#show', as: 'cart'
  get '/cart/:id', to: 'carts#show', as: 'cart_with_id'
  post '/cart/add/:product_id', to: 'carts#add_item', as: 'add_to_cart'
  patch '/cart/update/:product_id', to: 'carts#update_item', as: 'update_cart_item'  
  delete '/cart/remove/:product_id', to: 'carts#remove_item', as: 'remove_cart_item'
  delete '/cart/clear', to: 'carts#clear', as: 'clear_cart'

  # Pedidos
  resources :orders, except: [:edit, :update, :destroy] do
    member do
      patch :cancel
    end
    resources :payments, only: [:new, :create]
  end

  # Webhooks do Stripe
  post '/webhooks/stripe', to: 'payments#webhook'

  # API para busca
  namespace :api do
    namespace :v1 do
      resources :stores, only: [:index]
      resources :products, only: [:index]
    end
  end
end
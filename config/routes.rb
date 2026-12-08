Rails.application.routes.draw do
  devise_for :users
  root "home#index"
  get "about", to: "pages#about"

  # Подписка на рассылку с заглушки и из футера
  resources :subscribers, only: :create

  # Публичная часть: только опубликованные посты, адрес по slug — /posts/<slug>
  resources :posts, only: %i[ index show ], param: :slug do
    resources :comments, only: :create
  end

  # «Что проверить в смете»: чек-лист по типу продукта
  resources :checklists, only: %i[ index show ], param: :slug

  # Админка: все посты и CRUD, доступ только у администратора (Admin::BaseController)
  namespace :admin do
    root "dashboard#index"
    resources :rubrics
    resources :categories
    resources :posts
    resources :comments, only: :update
    resources :subscribers, only: %i[ index destroy ]
  end

  # API для мини-приложения: только чтение, JSON
  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      get "about", to: "about#show"
      resources :categories, only: :index
      resources :posts, only: %i[ index show ], param: :slug
      resources :questions, only: %i[ index show ], param: :slug
      resources :prices, only: :index
      resources :checklists, only: :show, param: :slug
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end

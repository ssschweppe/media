Rails.application.routes.draw do
  get "dev/ui", to: "materials#ui" if Rails.env.development?
  get "comparison", to: "materials#comparison"
  get "materials", to: "materials#index"
  get "materials/:rubric", to: "materials#index", as: :rubric
  get "materials/:rubric/:slug", to: "materials#show", as: :material
  resources :bookmarks, only: %i[index create destroy]
  resource :match_profile, only: :update
  devise_for :users, controllers: { registrations: "users/registrations" }
  get "account", to: "account/projects#index", as: :account
  namespace :account do
    resources :projects, except: :show do
      get :preview, on: :collection
      patch :primary, on: :member
    end
    resources :bookmarks, only: :index
    resources :questions, except: :destroy
    resource :profile, only: %i[show update destroy]
  end
  root "home#index"
  get "about", to: "pages#about"
  get "users/password/demo", to: "pages#password_demo", as: :password_demo

  # Подписка на рассылку с заглушки и из футера
  resources :subscribers, only: :create

  # Публичная часть: только опубликованные посты, адрес по slug — /posts/<slug>
  resources :posts, only: %i[ index show ], param: :slug do
    resources :comments, only: %i[create update destroy]
    post :useful, to: "reactions#toggle"
    get :join_discussion, to: "comments#join"
  end

  # «Что проверить в смете»: чек-лист по типу продукта
  resources :checklists, only: %i[ index show ], param: :slug

  # Админка: все посты и CRUD, доступ только у администратора (Admin::BaseController)
  namespace :admin do
    root "dashboard#index"
    resources :rubrics
    resources :categories
    resources :posts
    resources :questions, only: %i[index show update]
    resources :comments, only: %i[index update]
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

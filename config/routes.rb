# rubocop:disable Metrics/BlockLength
Rails.application.routes.draw do
  get 'landing_page/index'

  namespace :api, defaults: { format: :json } do
    resources :iterations

    scope module: 'v1', as: 'v1', constraints: Constraint.new(1) do
      resource :visitor, only: :create
      post 'sign_in', to: 'user_sessions#create'
      post 'sign_up', to: 'users#create'
      put 'reset_password', to: 'passwords#update'

      resources :automation_scenarios do
        member do
          get 'intersections'
          get 'differences'
          post 'archive'
          post 'unarchive'
        end
        resources :solutions, shallow: true
      end

      namespace :users do
        resource :profile, only: %i[show update] do
          resource :password, only: :update
        end
      end

      root to: 'roots#show'
    end
  end

  devise_for :users, controllers: {
    omniauth_callbacks: 'users/omniauth_callbacks',
    registrations: 'users/registrations'
  }

  namespace :users do
    resource :profile, only: %i[show update] do
      patch :update_password
    end
  end

  resources :automation_scenarios do
    member do
      post :archive
      post :unarchive
    end
  end
  resource :visitor, only: %i[show create]

  get '/health', to: 'health_check#health', defaults: { format: 'json' }
  get 'about', to: 'about#index'
  get 'privacy', to: 'privacy#index'

  root to: 'landing_page#index'
end
# rubocop:enable Metrics/BlockLength

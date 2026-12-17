# frozen_string_literal: true

# API routes for the custom extension.
Rails.application.routes.append do
  namespace :api, defaults: { format: 'json' } do
    namespace :v1 do
      resources :accounts, only: [] do
        scope module: :accounts do
          namespace :custom_ai do
            resource :settings, only: [:show, :update], controller: 'settings'
            resource :branding, only: [:show, :update], controller: 'branding'
            resources :knowledge_entries, only: [:index, :create, :update, :destroy]
            resources :test_messages, only: [:create]
          end
        end
      end
    end
  end
end

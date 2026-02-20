Rails.application.routes.draw do
  root "pages#home"
  get 'test/ai', to: 'test#ai_test'
  
  # Expert Knowledge Base
  resources :expert_knowledge, only: [:index, :new, :create]
  get 'expert_knowledge/category/:category', to: 'expert_knowledge#by_category', as: :expert_knowledge_by_category
  
  # Audits
  resources :audits, only: [:index, :show, :new, :create]
  post 'audits/quick', to: 'audits#run_quick', as: :quick_audit
  
  # Locations and Reviews
  resources :locations do
    resources :reviews, only: [:index] do
      member do
        post :dispute
        post :generate_reply
      end
      collection do
        post :seed
      end
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end

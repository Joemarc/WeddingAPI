# frozen_string_literal: true

Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Devise JWT auth
  devise_for :users, path: "api/v1/auth", path_names: {
    sign_in: "login",
    sign_out: "logout",
    registration: "register"
  }, controllers: {
    sessions: "api/v1/sessions",
    registrations: "api/v1/registrations",
    passwords: "api/v1/passwords"
  }

  namespace :api do
    namespace :v1 do
      # Current user
      get "me", to: "users#me"
      put "me", to: "users#update"
      get "me/dashboard", to: "users#dashboard"

      # Sites
      resources :sites do
        member do
          post :publish
          post :check_password
          get :wizard
        end

        # Nested resources
        resources :locations, shallow: true
        resources :events, shallow: true
        resources :guests, shallow: true do
          collection do
            post :import
            get :export
          end
        end
        resources :gallery_images, shallow: true, path: "gallery"
        resources :accommodations, shallow: true
        resources :faqs, shallow: true

        # RSVP stats
        get "rsvp/stats", to: "rsvps#stats"

        # AI endpoints
        namespace :ai, controller: "/api/v1/ai" do
          post :generate
          post "generate-sync", action: :generate_sync
          post :chat
          post :refine
          post :suggest
          get :conversations
        end

        # Website generation endpoints
        namespace :website, controller: "/api/v1/website" do
          post :generate
          post "generate-sync", action: :generate_sync
          post "generate-section", action: :generate_section
          post "regenerate-section", action: :regenerate_section
          get :preview
          get :download
          get :sections
        end
      end

      # Public site access
      get "sites/by-slug/:slug", to: "sites#show_by_slug"

      # Public website preview
      get "websites/:slug", to: "website#preview_public"

      # Public RSVP
      post "rsvp/:site_slug", to: "rsvps#create"

      # Payments
      post "payments/create-checkout", to: "payments#create_checkout"
      get "payments/status/:site_id", to: "payments#status"

      # New payment endpoints
      post "payments/upgrade-premium", to: "payments#upgrade_premium"
      post "payments/subscribe-pro", to: "payments#subscribe_pro"
      post "payments/subscribe-pro-plus", to: "payments#subscribe_pro_plus"
      post "payments/cancel-subscription", to: "payments#cancel_subscription"
      post "payments/reactivate-subscription", to: "payments#reactivate_subscription"
      get "payments/billing-portal", to: "payments#billing_portal"

      # Templates
      resources :templates, only: [ :index, :show ]

      # All guests across sites (for wedding planners / multi-site users)
      get "guests/all", to: "guests#all"

      # Uploads
      post "uploads/image", to: "uploads#create"
      delete "uploads/:id", to: "uploads#destroy"
    end
  end

  # Stripe Webhooks
  post "webhooks/stripe", to: "webhooks/stripe#create"

  # Sidekiq Web UI (mount in development/staging)
  require "sidekiq/web"
  mount Sidekiq::Web => "/sidekiq" if Rails.env.development?
end

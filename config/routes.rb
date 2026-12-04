# frozen_string_literal: true

Rails.application.routes.draw do
  site_host = ->(req) { Site.exists?(domain: req.host) }

  # Every upload goes through the server, so Active Storage's direct-upload endpoint has no
  # caller; open, it hands any visitor a signed blob id. Drawn before Active Storage's routes,
  # this one shadows it.
  match "#{ActiveStorage.routes_prefix}/direct_uploads", to: ->(_env) { [ 404, {}, [] ] }, via: :all

  # Devise
  devise_for :admin_users, path: :admin

  # Health Check
  mount Liveness::Status => "/status"

  mount Lookbook::Engine, at: "/lookbook" if Rails.env.development?

  get "sitemap", to: "sitemaps#show", format: :xml, constraints: { format: :xml }

  scope "/(:lang)", lang: /#{I18n.available_locales.join('|')}/ do
    # TODO: Use get instead resources
    root to: "pages#index", format: false
    resources :news, only: %i[index show]
    resources :speakers, only: %i[index show]
    resource :agenda, only: %i[show]
    resources :sponsors, only: %i[index]
    resources :indie_spaces, only: %i[index]
    resources :night_market, only: %i[index]
    get :code_of_conduct, to: "pages#coc"
  end

  namespace :admin do
    authenticated :admin_user, ->(admin) { admin.super_admin? } do
      mount Flipper::UI.app(Flipper) => "/flipper"
    end

    root "dashboard#index"

    resources :news, except: :show do
      member do
        get :preview
      end
    end

    resource :profile, only: %i[edit update]

    resources :menu_items, except: :show
    resources :sliders, except: :show
    resources :blocks, except: :show
    resources :plans, except: :show

    resources :sponsor_levels, except: :show
    resources :sponsors, except: :show
    resource :sponsor_copy, only: %i[new create]

    resources :speakers, except: :show
    resource :speaker_copy, only: %i[new create]
    resources :sessions, except: :show
    resources :slots, except: :show
    resources :rooms, except: :show
    resources :agenda_times, except: :show
    resources :days, except: :show
    resources :tags, except: :show

    resource :indie_space, only: %i[edit update]
    namespace :indie_space do
      resources :games, except: :show
    end

    namespace :night_market do
      resources :games, except: :show
    end

    resources :direct_uploads, only: %i[create]

    constraints site_host do
      resource :options, only: %w[edit update]
    end

    constraints ->(req) { !site_host.call(req) } do
      resources :sites, except: :show
      resources :users, except: %i[show destroy] do
        member do
          patch :deactivate
          patch :reactivate
        end
      end
    end
  end
end

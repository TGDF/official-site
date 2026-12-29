# frozen_string_literal: true

Rails.application.routes.draw do
  site_host = ->(req) { Site.exists?(domain: req.host) }
  # Administrators sign in on the default domain only, so their agents do too.
  admin_mcp = ->(req) { req.host == Settings.site.default_domain && Flipper.enabled?(:mcp_admin) }

  # Every upload goes through the server, so Active Storage's direct-upload endpoint has no
  # caller; open, it hands any visitor a signed blob id. Drawn before Active Storage's routes,
  # this one shadows it.
  match "#{ActiveStorage.routes_prefix}/direct_uploads", to: ->(_env) { [ 404, {}, [] ] }, via: :all

  # Devise draws session routes only for password sign-in, so passkey sign-in draws its own.
  devise_for :admin_users, path: :admin, controllers: { sessions: "admin_users/sessions", passkeys: "admin_users/passkeys" }
  devise_scope :admin_user do
    get "admin/sign_in", to: "admin_users/sessions#new", as: :new_admin_user_session
    post "admin/sign_in", to: "admin_users/sessions#create", as: :admin_user_session
    delete "admin/sign_out", to: "admin_users/sessions#destroy", as: :destroy_admin_user_session
  end
  scope "admin", module: :admin_users, as: :admin_user do
    # Opening a link only shows it; using it (update) signs in.
    resources :enrollments, only: %i[show update], param: :token
    resource :verification, only: %i[new create] do
      post :options
    end
  end

  # Health Check
  mount Liveness::Status => "/status"

  mount Lookbook::Engine, at: "/lookbook" if Rails.env.development?

  get "sitemap", to: "sitemaps#show", format: :xml, constraints: { format: :xml }

  # The public MCP endpoint; the transport answers each method, refusing what a stateless server does not serve.
  match "mcp", to: "mcp#handle", via: %i[get post delete], format: false

  # An administrator's agent signs in through Doorkeeper, then calls the admin MCP endpoint.
  constraints admin_mcp do
    scope format: false do
      use_doorkeeper scope: "admin/oauth" do
        controllers authorizations: "admin_users/authorizations"
        skip_controllers :applications, :authorized_applications, :token_info
      end
    end
    match "mcp/admin", to: "admin_mcp#handle", via: %i[get post delete], format: false
    get ".well-known/oauth-protected-resource/mcp/admin", to: "admin_mcp#metadata", format: false
  end

  # Agents start here: an index of the Markdown pages, and the API catalog naming the MCP endpoint.
  get "llms.txt", to: "agents#llms", format: false, as: :llms
  get ".well-known/api-catalog", to: "agents#api_catalog", format: false, as: :api_catalog

  scope "/(:lang)", lang: /#{I18n.available_locales.join('|')}/ do
    # TODO: Use get instead resources
    root to: "pages#index", format: false
    # Agents read the home page as Markdown at /index.md; the root itself takes no format.
    get "index", to: "pages#index", format: true, constraints: { format: :md }, as: :markdown_index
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

    resources :passkeys, only: %i[index edit update]

    resources :menu_items, except: :show
    resources :sliders, except: :show
    resources :blocks, except: :show
    resources :plans, except: :show
    resources :sub_events, except: :show

    resources :sponsor_levels, except: :show
    resources :sponsors, except: :show
    resource :sponsor_copy, only: %i[new create]

    resources :speakers, except: :show
    resource :speaker_copy, only: %i[new create]
    resources :sessions, except: :show
    resource :agenda, only: :show
    resources :slots, except: %i[show index]
    resources :rooms, except: %i[show index] do
      resource :position, only: :update, module: :rooms
    end
    resources :days, except: %i[show index]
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
      resource :section_statuses, only: %w[edit update]
      resource :proposal_options, only: %w[edit update]
      resource :ticket_options, only: %w[edit update]
    end

    constraints ->(req) { !site_host.call(req) } do
      resources :sites, except: :show
      resources :users, except: %i[show destroy] do
        member do
          patch :deactivate
          patch :reactivate
          patch :reset_sign_in
        end
      end
    end
  end
end

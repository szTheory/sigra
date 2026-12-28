defmodule SigraInstallGoldenTmpWeb.Router do
  use SigraInstallGoldenTmpWeb, :router

  import SigraInstallGoldenTmpWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {SigraInstallGoldenTmpWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", SigraInstallGoldenTmpWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  # Other scopes may use custom stacks.
  # scope "/api", SigraInstallGoldenTmpWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:sigra_install_golden_tmp, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: SigraInstallGoldenTmpWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  # Sigra authentication

  pipeline :sigra_token_page do
    plug :put_secure_browser_headers, %{"referrer-policy" => "no-referrer"}
  end

  pipeline :require_authenticated do
    plug :require_authenticated_user
    plug :check_account_active
    plug :require_mfa
  end

  pipeline :require_sudo do
    plug Sigra.Plug.RequireSudo, error_handler: SigraInstallGoldenTmpWeb.AuthErrorHandler
  end

  pipeline :require_mfa_capability do
    plug :ensure_mfa_capability
  end

  pipeline :require_passkeys_capability do
    plug :ensure_passkeys_capability
  end

  pipeline :require_auth_settings_capability do
    plug :ensure_auth_settings_capability
  end

  # Opt-in organization-aware pipelines.
  # Apps that want to gate routes by active organization membership
  # pipe_through :require_org (any active membership) or
  # :require_org_owner (owner role only). These wire into
  # the organization picker + switcher.
  pipeline :require_org do
    plug Sigra.Plug.RequireMembership, error_handler: SigraInstallGoldenTmpWeb.AuthErrorHandler
  end

  pipeline :require_org_owner do
    plug Sigra.Plug.RequireMembership,
      error_handler: SigraInstallGoldenTmpWeb.AuthErrorHandler,
      roles: [:owner]
  end

  # MFA challenge (accessible with mfa_pending sessions)
  scope "/users", SigraInstallGoldenTmpWeb do
    pipe_through [:browser, :require_mfa_capability]

    live_session :sigra_mfa_challenge,
      on_mount: [{SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated}] do
      live "/mfa", MFAChallengeLive
    end

    post "/mfa", MFAChallengeController, :create

  end


    scope "/users", SigraInstallGoldenTmpWeb do
      pipe_through [:browser, :sigra_token_page]

      live_session :sigra_confirmation,
        on_mount: [{SigraInstallGoldenTmpWeb.UserAuth, :mount_current_scope}] do

    live "/confirm", ConfirmationLive
    live "/confirm/:token", ConfirmationLive, :confirm
      end
    end



  scope "/users", SigraInstallGoldenTmpWeb do
    pipe_through [:browser, :sigra_token_page, :require_authenticated]

    live_session :sigra_email_change_confirmation,
      on_mount: [{SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated}] do
      live "/settings/confirm-email", SettingsLive, :confirm_email
    end
  end



    scope "/users", SigraInstallGoldenTmpWeb do
      pipe_through [:browser, :sigra_token_page, :redirect_if_user_is_authenticated]

    live "/reset-password/:token", ResetPasswordLive, :edit
    end


  scope "/users", SigraInstallGoldenTmpWeb do
    pipe_through [:browser, :redirect_if_user_is_authenticated]

    # Login page is a plain controller, not a LiveView.
    get "/log_in", SessionController, :new

    live "/register", RegistrationLive

    post "/log_in", SessionController, :create
    get "/log_in/:token", SessionController, :magic_link


    live "/reset-password", ResetPasswordLive, :new

  end

  scope "/users", SigraInstallGoldenTmpWeb do
    pipe_through [:browser, :require_authenticated]

    delete "/log_out", SessionController, :delete

    live_session :sigra_session_management,
      on_mount: [{SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated}] do
    live "/sessions", Auth.SessionLive, :index
    end

      get "/sudo", Auth.SudoController, :new
      post "/sudo", Auth.SudoController, :create
      post "/sudo/email-link", Auth.SudoController, :email_link

    live_session :sigra_account_lifecycle,
      on_mount: [{SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated}] do
      live "/settings", SettingsLive, :edit
      live "/reactivation", ReactivationLive
    end

  end


    scope "/users", SigraInstallGoldenTmpWeb do
      pipe_through [:browser, :sigra_token_page, :require_authenticated]

      get "/sudo/confirm/:token", Auth.SudoController, :confirm
      post "/sudo/confirm", Auth.SudoController, :confirm_email
    end


  scope "/users", SigraInstallGoldenTmpWeb do
    pipe_through [:browser, :require_auth_settings_capability, :require_authenticated, :require_sudo]

    live_session :sigra_mfa_settings,
      on_mount: [{SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated}] do
      live "/settings/mfa", MFASettingsLive
    end

  end


  # Single unscoped InvitationAcceptLive at
  # /invitations/:token/accept. This route MUST remain outside any
  # `:require_authenticated` pipeline so both anonymous visitors
  # (signup branch) and signed-in visitors (accept / mismatch branch)
  # reach the same LiveView, which branches on `@branch` at mount.
  scope "/", SigraInstallGoldenTmpWeb do
    pipe_through [:browser, :sigra_token_page]

    live_session :invitations_public,
      on_mount: [{SigraInstallGoldenTmpWeb.UserAuth, :mount_current_scope}] do
      live "/invitations/:token/accept", InvitationAcceptLive
    end
  end

  # Sigra organizations
  pipeline :org_scoped do
    plug Sigra.Plug.LoadOrganizationFromSlug,
      error_handler: SigraInstallGoldenTmpWeb.AuthErrorHandler,
      organizations: SigraInstallGoldenTmp.Organizations,
      session_store: Sigra.SessionStores.Ecto,
      session_store_opts: [repo: SigraInstallGoldenTmp.Repo, session_schema: SigraInstallGoldenTmp.Accounts.UserSession],
      scope_module: SigraInstallGoldenTmp.Accounts.Scope

    plug Sigra.Plug.RequireMembership,
      error_handler: SigraInstallGoldenTmpWeb.AuthErrorHandler
  end

  scope "/", SigraInstallGoldenTmpWeb do
    pipe_through [:browser, :require_authenticated]

    # POST /organizations/switch MUST be defined before the scoped block
    # below so Phoenix's definition-order matching doesn't interpret
    # "switch" as a slug.
    post "/organizations/switch", OrganizationSwitchController, :update

    live_session :organizations_unscoped,
      on_mount: [
        {SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated},
        {SigraInstallGoldenTmpWeb.UserAuth, :assign_user_organizations}
      ] do
      live "/organizations", OrganizationsLive.Index, :index
      live "/organizations/new", OrganizationsLive.New, :new
    end
  end

  scope "/organizations/:org", SigraInstallGoldenTmpWeb do
    pipe_through [:browser]

    get "/sso", EnterpriseSSOController, :new
    post "/sso", EnterpriseSSOController, :create
    get "/sso/callback", EnterpriseSSOController, :callback
  end

  scope "/organizations/:org", SigraInstallGoldenTmpWeb do
    pipe_through [:browser, :require_authenticated, :org_scoped]

    live_session :organization_scoped,
      on_mount: [
        {SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated},
        {SigraInstallGoldenTmpWeb.UserAuth, :assign_user_organizations},
        {Sigra.LiveView.OrganizationScope,
         [organizations: SigraInstallGoldenTmp.Organizations, scope_module: SigraInstallGoldenTmp.Accounts.Scope]}
      ] do
      live "/settings", OrganizationSettingsLive, :edit
      live "/members", OrganizationMembersLive, :index
    end
  end


# Sigra passkeys
scope "/users", SigraInstallGoldenTmpWeb do
  pipe_through [:browser, :require_mfa_capability, :require_passkeys_capability]

  post "/mfa/passkey", SessionController, :complete_mfa_passkey
  post "/mfa/passkey/options", SessionController, :passkey_mfa_options
end

scope "/users", SigraInstallGoldenTmpWeb do
  pipe_through [:browser, :require_passkeys_capability, :redirect_if_user_is_authenticated]

  post "/log_in/passkey", SessionController, :complete_passkey
  post "/log_in/passkey/options", SessionController, :passkey_authentication_options
end

scope "/users", SigraInstallGoldenTmpWeb do
  pipe_through [:browser, :require_passkeys_capability, :require_authenticated, :require_sudo]

  post "/settings/mfa/passkeys/options", SessionController, :passkey_registration_options
  post "/settings/mfa/passkeys", SessionController, :complete_passkey_registration
  post "/settings/mfa/passkeys/:id/delete", SessionController, :delete_passkey
end


  pipeline :admin_global do
    plug Sigra.Plug.RequireAdminAccess,
      error_handler: SigraInstallGoldenTmpWeb.AuthErrorHandler,
      policy: SigraInstallGoldenTmp.SigraAdminPolicy,
      mode: :global
  end


  pipeline :admin_organization do
    plug Sigra.Plug.RequireAdminAccess,
      error_handler: SigraInstallGoldenTmpWeb.AuthErrorHandler,
      policy: SigraInstallGoldenTmp.SigraAdminPolicy,
      mode: :organization,
      organizations: SigraInstallGoldenTmp.Organizations
  end


  # Sigra admin
  scope "/", alias: false do
    pipe_through [:browser, :require_authenticated, :admin_global]

    post "/admin/users/:id/impersonation", SigraInstallGoldenTmpWeb.Admin.ImpersonationController, :create
    get "/admin/audit/export.csv", SigraInstallGoldenTmpWeb.Admin.AuditExportController, :index
    get "/admin/users/:id/audit/export.csv", SigraInstallGoldenTmpWeb.Admin.AuditExportController, :index
  end

  scope "/", alias: false do
    pipe_through [:browser, :require_authenticated, :admin_global]

    live_session :admin_global,
      layout: {SigraInstallGoldenTmpWeb.Layouts, :admin},
      on_mount: [
        {SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated},
        {Sigra.LiveView.AdminScope,
         [
           mode: :global,
           organizations: SigraInstallGoldenTmp.Organizations,
           policy: SigraInstallGoldenTmp.SigraAdminPolicy,
           login_path: "/users/log_in"
         ]}
      ] do
      live "/admin", Elixir.Sigra.Admin.Live.IndexLive, :index
      live "/admin/audit", Elixir.Sigra.Admin.Live.AuditIndexLive, :index
      live "/admin/auth-branding", Elixir.Sigra.Admin.Live.BrandingLive, :index
      live "/admin/users", Elixir.Sigra.Admin.Live.UsersIndexLive, :index
      live "/admin/users/:id", Elixir.Sigra.Admin.Live.UserShowLive, :show
      live "/admin/users/:id/audit", Elixir.Sigra.Admin.Live.AuditUserLive, :show
      live "/admin/users/:id/sessions", Elixir.Sigra.Admin.Live.UserSessionsLive, :show
    end
  end


  scope "/admin/organizations/:org", alias: false do
    pipe_through [:browser, :require_authenticated, :admin_organization]

    post "/users/:id/impersonation", SigraInstallGoldenTmpWeb.Admin.ImpersonationController, :create
    get "/audit/export.csv", SigraInstallGoldenTmpWeb.Admin.AuditExportController, :index
    get "/users/:id/audit/export.csv", SigraInstallGoldenTmpWeb.Admin.AuditExportController, :index
  end

  scope "/admin/organizations/:org", alias: false do
    pipe_through [:browser, :require_authenticated, :admin_organization]

    live_session :admin_organization,
      layout: {SigraInstallGoldenTmpWeb.Layouts, :admin},
      on_mount: [
        {SigraInstallGoldenTmpWeb.UserAuth, :ensure_authenticated},
        {Sigra.LiveView.AdminScope,
         [
           mode: :organization,
           organizations: SigraInstallGoldenTmp.Organizations,
           policy: SigraInstallGoldenTmp.SigraAdminPolicy,
           login_path: "/users/log_in"
         ]}
      ] do
      live "/", Elixir.Sigra.Admin.Live.OrganizationLive, :show
      live "/audit", Elixir.Sigra.Admin.Live.AuditIndexLive, :index
      live "/users", Elixir.Sigra.Admin.Live.UsersIndexLive, :index
      live "/users/:id", Elixir.Sigra.Admin.Live.UserShowLive, :show
      live "/users/:id/audit", Elixir.Sigra.Admin.Live.AuditUserLive, :show
      live "/users/:id/sessions", Elixir.Sigra.Admin.Live.UserSessionsLive, :show
    end
  end


  scope "/", SigraInstallGoldenTmpWeb do
    pipe_through [:browser, :require_authenticated]

    delete "/impersonation", Admin.ImpersonationController, :delete
  end

end

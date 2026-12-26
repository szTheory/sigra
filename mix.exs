defmodule Sigra.MixProject do
  use Mix.Project

  @version "1.7.2"
  @source_url "https://github.com/sztheory/sigra"

  def project do
    [
      app: :sigra,
      version: @version,
      elixir: "~> 1.18",
      elixirc_paths: elixirc_paths(Mix.env()),
      elixirc_options: elixirc_options(),
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases(),
      # test_load_filters: tells `mix test` which files to load via require.
      # We use a negative lookahead to keep root `mix test` out of:
      #   - test/example/ — the example app subproject (plan 10-06), its own Mix project
      #   - test/fixtures/ — golden-diff snapshot trees (plan 11-01) that reference
      #     ephemeral project modules like SigraInstallGoldenTmpWeb which don't exist
      #     in the library compile env. Mix 1.19 auto-discovers .ex/.exs files under
      #     test/ for compilation unless filtered out.
      #
      # Matches:   test/sigra/auth_test.exs, test/support/data_case.ex
      # Excludes:  test/example/**, test/fixtures/install_golden/**
      test_load_filters: [~r"^test/(?!example/|fixtures/)"],
      # Mix 1.19 warns on every `*.{ex,exs}` under `test/` that is neither
      # loaded nor explicitly ignored. The example subproject and fixture trees
      # contain compiled copies under `test/example/_build/` etc.; ignore the
      # whole subtrees so `mix test` at the library root stays warning-clean.
      test_ignore_filters: [
        &String.starts_with?(&1, "test/example/"),
        &String.starts_with?(&1, "test/fixtures/")
      ],
      name: "Sigra",
      description:
        "A library of hardened primitives plus generators that put ordinary authentication code " <>
          "for Phoenix in your repo.",
      source_url: @source_url,
      homepage_url: @source_url,
      package: package(),
      docs: docs()
    ]
  end

  def application do
    [
      extra_applications: [:logger, :crypto],
      mod: {Sigra.Application, []}
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Silence undefined-function warnings for optional deps and for internal
  # modules that are conditionally compiled behind optional-dep guards. When
  # Sigra is pulled in by a consumer that doesn't add these deps to its own
  # mix.exs, the compiler would otherwise warn on every reference and break
  # `mix compile --warnings-as-errors` downstream.
  defp elixirc_options do
    [
      no_warn_undefined: [
        # Optional deps (mix.exs: optional: true)
        Bcrypt,
        Hammer,
        Swoosh.Email,
        Threadline,
        Threadline.ActorRef,
        Threadline.AuditChange,
        Threadline.AuditTransaction,
        Oban,
        Oban.Worker,
        Oban.Job,
        Assent.Strategy.Apple,
        Assent.Strategy.Facebook,
        Assent.Strategy.Github,
        Assent.Strategy.Google,
        Assent.Strategy.OIDC,
        Joken,
        Joken.Signer,
        Joken.Config,
        EQRCode,
        Chimeway,
        Chimeway.Notifier,
        # Internal modules defined only when an optional dep is loaded
        Sigra.Integrations.Chimeway,
        Sigra.Workers.AccountDeletion,
        Sigra.Workers.AuditCleanup,
        Sigra.Workers.AuditForward,
        Sigra.Workers.EmailDelivery,
        Sigra.Workers.TokenCleanup
      ]
    ]
  end

  defp deps do
    [
      {:phoenix, "~> 1.8"},
      {:phoenix_live_view, "~> 1.1"},
      {:ecto, "~> 3.12"},
      {:ecto_sql, "~> 3.12"},
      {:flop, "~> 0.26.3"},
      {:flop_phoenix, "~> 0.26.0"},
      {:nimble_options, "~> 1.1"},
      {:argon2_elixir, "~> 4.1"},
      {:comeonin, "~> 5.3"},
      # Optional deps
      {:bcrypt_elixir, "~> 3.3", optional: true},
      {:hammer, "~> 7.3", optional: true},
      {:swoosh, "~> 1.5", optional: true},
      {:oban, "~> 2.17", optional: true},
      {:assent, "~> 0.3", optional: true},
      {:joken, "~> 2.6", optional: true},
      {:nimble_totp, "~> 1.0"},
      {:cloak_ecto, "~> 1.3"},
      {:wax_, "~> 0.7"},
      {:threadline, "~> 0.5", optional: true},
      # Optional Chimeway bridge — host adds `{:chimeway, "~> 1.0"}`; local dev may use CHIMEWAY_PATH path dep.
      {:chimeway, "~> 1.0", optional: true},
      {:eqrcode, "~> 0.2.1", optional: true},
      # Dev/test
      {:ex_doc, "~> 0.40", only: :dev, runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:mox, "~> 1.1", only: :test},
      {:stream_data, "~> 1.1", only: [:dev, :test]},
      # Repository-only security override: Threadline releases through 0.9 still declare
      # their optional Hackney edge as ~> 1.18, while tzdata 1.1.5 supports remediated 4.x.
      # Keep this out of Sigra's runtime/package surface and remove it once Threadline's
      # published constraint accepts Hackney 4.
      {:hackney, "~> 4.7", only: [:dev, :test], runtime: false, override: true},
      # Postgres driver. Required at runtime when threadline (optional) is used;
      # also used by opt-in `:postgres` tagged tests (e.g. `test/sigra/audit/query_index_test.exs`)
      # that assert Query plans against a live Postgres repo. Excluded from default test runs
      # via `ExUnit.start(exclude: [:postgres])` in test/test_helper.exs.
      {:postgrex, "~> 0.17"}
    ]
  end

  # ci: audit_45 — single scoped `mix test …` bundle (matches 45-06-SUMMARY; no bare root `mix test`).
  defp aliases do
    [
      # DX-01: local mirror of the PR-fast required gate.
      # Prerequisites: live Postgres (see scripts/db/up.sh + source tmp/db.env) and phx_new 1.8.8
      # archive installed locally (mix archive.install --force hex phx_new 1.8.8).
      #
      # Phase 260 (BGEN-05, owner decision #13): the two shipped-CSS guards run here,
      # right after compile and before any test step, so a raw hex, raw px or
      # `transition: all` in the shipped admin CSS (or a token drifting from its doc)
      # fails fast, on every PR, through the required Library tests shard
      # (`MIX_ENV=test mix ci`) with no .github change. The two `.test.sh` self-test
      # twins are deliberately NOT here: Test G in admin-css-conformance.test.sh fails
      # on a dirty tracked tree, so they stay separately run self-tests.
      # Pinned by test/sigra/planning/phase_260_ci_alias_contract_test.exs.
      ci: [
        "format --check-formatted",
        "deps.get --check-locked",
        "deps.unlock --check-unused",
        "compile --warnings-as-errors",
        "cmd bash scripts/ci/admin-css-conformance.sh",
        "cmd bash scripts/ci/admin-token-completeness.sh",
        "test --exclude scaffold",
        "ci.install_golden",
        "sigra.dep_off"
      ],
      "ci.audit_45": [
        "test test/sigra/oauth/ test/sigra/workers/account_deletion_test.exs test/sigra/account/deletion_test.exs test/sigra/account_audit_atomicity_test.exs test/sigra/auth/login_and_lockout_audit_atomicity_test.exs test/sigra/impersonation_test.exs test/sigra/suspicious_login_test.exs test/sigra/lockout_test.exs test/sigra/mfa_audit_atomicity_test.exs test/sigra/api_token_audit_atomic_test.exs"
      ],
      "ci.install_golden": [
        "cmd bash scripts/ci/installer-tests.sh test/sigra/install/double_install_test.exs test/sigra/install/features/passkeys_js_test.exs test/sigra/install/features/admin_js_test.exs test/sigra/install/generator_passkeys_opt_out_test.exs test/sigra/install/golden_diff_test.exs test/sigra/install/idempotency_test.exs test/sigra/install/vault_promotion_test.exs test/upgrade_test.exs"
      ],
      # Local repro of the CI dep-off lane. The harness owns the destructive
      # unlock/clean sequence and restores the locked dependency state afterward.
      # Usage: MIX_ENV=test mix sigra.dep_off
      # (assumes deps are already compiled; CI lane compiles deps before calling this)
      "sigra.dep_off": ["cmd bash scripts/ci/sigra-dep-off.sh"],
      # Boot the ephemeral Dockerized test Postgres. NOTE: a mix alias runs in a
      # child process and cannot export env into your shell — after this, load
      # the port via `source tmp/db.env` (or direnv) before running `mix test`.
      "test.db": ["cmd scripts/db/up.sh"]
    ]
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{
        "Changelog" => "#{@source_url}/blob/main/CHANGELOG.md",
        "Documentation" => "https://hexdocs.pm/sigra",
        "GitHub" => @source_url
      },
      files: ~w(lib priv docs .formatter.exs mix.exs README.md LICENSE CHANGELOG.md)
    ]
  end

  defp docs do
    [
      # ExDoc only autolinks extras by basename; the entries below suppress references
      # the tool cannot resolve — hidden Application helpers and a behaviour callback
      # (a `@callback`, not a public function ExDoc can autolink).
      skip_undefined_reference_warnings_on: [
        # Phase 131: hidden Application helpers referenced in moduledocs; suppressed pending
        # a @doc false / @moduledoc false strategy alignment in a future phase.
        "lib/sigra/audit/forwarder.ex",
        "lib/sigra/audit/forwarders.ex",
        "lib/sigra/audit/forwarders/noop.ex",
        "lib/sigra/audit/forwarders/threadline.ex",
        "lib/sigra/workers/audit_forward.ex",
        # Phase 132: recipe files reference hidden Application helpers and the Sigra.Mailer
        # behaviour callback (which is a @callback, not a @doc function).
        "guides/recipes/companion-libs/threadline.md",
        "guides/recipes/companion-libs/mailglass.md"
      ],
      main: "demo-showcase",
      # Hex/ExDoc: before mix hex.publish, ensure git tag v#{@version} exists or "View source" on hexdocs returns 404.
      source_ref: "v#{@version}",
      source_url: @source_url,
      favicon: "docs/assets/brand/favicon.svg",
      formatters: ["html", "markdown"],
      assets: %{
        "docs/assets" => "assets",
        "guides/assets" => "assets",
        [{"docs_config.js", ""}] => "."
      },
      before_closing_head_tag: &before_closing_head_tag/1,
      before_closing_body_tag: &before_closing_body_tag/1,
      extras: [
        {"README.md", title: "Sigra"},
        "CONTRIBUTING.md",
        "SECURITY.md",
        "MAINTAINING.md",
        "LICENSE",
        "CHANGELOG.md",
        "guides/introduction/installation.md",
        "guides/introduction/getting-started.md",
        "guides/introduction/architecture.md",
        "guides/introduction/code-walkthrough.md",
        "guides/introduction/contract.md",
        "guides/introduction/first-hour.md",
        "guides/introduction/intermediate-production-path.md",
        "guides/reference/generator-options.md",
        "guides/reference/admin-ui-principles.md",
        "guides/reference/admin-design-contract.md",
        "guides/introduction/troubleshooting-install.md",
        "guides/introduction/upgrading-to-v1.7.md",
        "guides/introduction/upgrading-to-v1.8.md",
        "guides/introduction/upgrading-to-v1.10.md",
        "guides/introduction/upgrading-to-v1.11.md",
        "guides/introduction/upgrading-to-v1.12.md",
        "guides/introduction/upgrading-to-v1.46.md",
        "guides/introduction/upgrading-to-v1.5.md",
        "guides/introduction/upgrading-to-v1.0.md",
        "guides/introduction/upgrading-to-v1.1.md",
        "guides/introduction/migrating-from-phx-gen-auth.md",
        "guides/introduction/migrating-from-pow-guardian-ueberauth.md",
        "guides/introduction/suite-integration.md",
        "guides/introduction/demo-showcase.md",
        "guides/flows/registration.md",
        "guides/flows/login-and-logout.md",
        "guides/flows/password-reset.md",
        "guides/flows/mfa.md",
        "guides/flows/oauth.md",
        "guides/flows/api-authentication.md",
        "guides/flows/account-lifecycle.md",
        "guides/flows/audit-logging.md",
        "docs/audit-semantics.md",
        "docs/uat-ci-coverage.md",
        "docs/ga-evidence.md",
        "docs/launch/v1.0/announcement.md",
        "docs/launch/v1.0/alternatives.md",
        "docs/launch/v1.0/evidence.md",
        "docs/nyquist-posture-matrix.md",
        "docs/NEXT-STEPS-MANUAL.md",
        "guides/recipes/local-development.md",
        "guides/recipes/testing.md",
        "guides/recipes/subdomain-auth.md",
        "guides/recipes/custom-user-fields.md",
        "guides/recipes/multi-tenant.md",
        "guides/recipes/passkeys.md",
        "guides/recipes/deployment.md",
        "guides/recipes/auth-branding.md",
        "guides/recipes/companion-oauth-provider.md",
        "guides/recipes/companion-libs/threadline.md",
        "guides/recipes/companion-libs/mailglass.md",
        "guides/recipes/companion-libs/accrue.md",
        "guides/recipes/companion-libs/lockspire.md",
        "guides/recipes/companion-libs/relyra.md",
        "guides/recipes/companion-libs/rulestead.md"
      ],
      groups_for_extras: [
        Introduction: ~r{guides/introduction/.?},
        Reference: ~r{guides/reference/.?},
        Flows: ~r{guides/flows/.?},
        "Companion Libraries": ~r{guides/recipes/companion-libs/.?},
        Recipes: ~r{guides/recipes/[^/]+\.md$},
        Docs: ~r{^docs/|^SECURITY\.md$}
      ],
      groups_for_modules: [
        Core: [Sigra, Sigra.Auth, Sigra.Config, Sigra.Crypto],
        Plugs: ~r{Sigra.Plug.*},
        MFA: ~r{Sigra.MFA.*},
        Audit: ~r{Sigra.Audit.*},
        Testing: [Sigra.Testing]
      ]
    ]
  end

  defp before_closing_head_tag(:html) do
    ~S"""
    <style>
      .sigra-mermaid {
        --sigra-diagram-ring: rgba(15, 23, 42, 0.08);
        margin: 1.5rem 0;
        overflow-x: auto;
        padding: 1rem;
        border-radius: 0.75rem;
        background: transparent;
        box-shadow:
          0 0 0 1px var(--sigra-diagram-ring),
          0 1px 2px -1px rgba(15, 23, 42, 0.08),
          0 2px 6px rgba(15, 23, 42, 0.04);
        color: inherit;
        text-align: center;
      }

      body.dark .sigra-mermaid {
        --sigra-diagram-ring: rgba(255, 255, 255, 0.1);
        box-shadow: 0 0 0 1px var(--sigra-diagram-ring);
      }

      .sigra-mermaid svg {
        display: block;
        width: 100%;
        min-width: 42rem;
        max-width: none;
        height: auto;
        margin: 0 auto;
      }

      @media (min-width: 48rem) {
        .sigra-mermaid svg {
          min-width: 0;
          max-width: 100%;
        }
      }
    </style>
    <script
      data-sigra-mermaid
      defer
      crossorigin="anonymous"
      integrity="sha384-T/0lMUdJpd2S1ZHtRiofG3htU3xPCrFVeAQ1UUE2TJwlEJSV5NUwn30kP28n238E"
      src="https://cdn.jsdelivr.net/npm/mermaid@11.16.0/dist/mermaid.min.js"
    ></script>
    <link rel="stylesheet" href="assets/brand/sigra-exdoc.css" />
    <link rel="stylesheet" href="assets/brand/sigra-exdoc-shell.css" />
    """
  end

  defp before_closing_head_tag(:epub), do: ""
  defp before_closing_head_tag(_format), do: ""

  defp before_closing_body_tag(:html) do
    ~S"""
    <script>
      (() => {
        if (window.__sigraMermaidHookInstalled) return;

        window.__sigraMermaidHookInstalled = true;
        let graphSequence = 0;
        let renderQueue = Promise.resolve();
        let warned = false;

        const warnOnce = (error) => {
          if (warned) return;
          warned = true;
          console.warn(
            "Sigra docs could not render a Mermaid diagram; source or the last successful diagram remains visible.",
            error
          );
        };

        const docsTheme = () =>
          document.body.classList.contains("dark") ? "dark" : "default";

        const renderExistingDiagram = async (wrapper, theme) => {
          if (
            wrapper.dataset.mermaidTheme === theme ||
            wrapper.dataset.mermaidRendering === "true"
          ) {
            return;
          }

          wrapper.dataset.mermaidRendering = "true";

          try {
            const graphId = "sigra-mermaid-" + (++graphSequence);
            const {svg, bindFunctions} =
              await window.mermaid.render(graphId, wrapper.dataset.mermaidSource);
            const rendered = document.createElement("div");
            rendered.innerHTML = svg;
            wrapper.replaceChildren(...rendered.childNodes);
            wrapper.dataset.mermaidTheme = theme;

            if (typeof bindFunctions === "function") bindFunctions(wrapper);
          } catch (error) {
            warnOnce(error);
          } finally {
            delete wrapper.dataset.mermaidRendering;
          }
        };

        const renderSourceDiagram = async (code, theme) => {
          const source = code.parentElement;
          if (!source || code.dataset.mermaidPending === "true") return;

          code.dataset.mermaidPending = "true";

          try {
            const graphId = "sigra-mermaid-" + (++graphSequence);
            const {svg, bindFunctions} = await window.mermaid.render(graphId, code.textContent);
            const wrapper = document.createElement("div");
            wrapper.className = "sigra-mermaid";
            wrapper.dataset.mermaidSource = code.textContent;
            wrapper.dataset.mermaidTheme = theme;
            wrapper.innerHTML = svg;

            source.insertAdjacentElement("afterend", wrapper);
            if (typeof bindFunctions === "function") bindFunctions(wrapper);
            code.dataset.mermaidRendered = "true";
            source.hidden = true;
          } catch (error) {
            warnOnce(error);
          } finally {
            delete code.dataset.mermaidPending;
          }
        };

        const renderMermaid = async () => {
          const blocks = document.querySelectorAll(
            "pre > code.mermaid:not([data-mermaid-rendered]):not([data-mermaid-pending])"
          );
          const diagrams = document.querySelectorAll(
            ".sigra-mermaid[data-mermaid-source]"
          );

          if (!window.mermaid || (blocks.length === 0 && diagrams.length === 0)) return;

          const theme = docsTheme();
          window.mermaid.initialize({
            startOnLoad: false,
            securityLevel: "strict",
            suppressErrorRendering: true,
            theme
          });

          for (const wrapper of diagrams) {
            await renderExistingDiagram(wrapper, theme);
          }

          for (const code of blocks) {
            await renderSourceDiagram(code, theme);
          }
        };

        const scheduleMermaidRender = () => {
          renderQueue = renderQueue.then(renderMermaid).catch(warnOnce);
        };

        new MutationObserver(scheduleMermaidRender).observe(document.body, {
          attributes: true,
          attributeFilter: ["class"]
        });

        window.addEventListener("exdoc:loaded", scheduleMermaidRender);
        document.querySelector("script[data-sigra-mermaid]")
          ?.addEventListener("load", scheduleMermaidRender, {once: true});

        if (document.readyState === "loading") {
          window.addEventListener("DOMContentLoaded", scheduleMermaidRender, {once: true});
        } else {
          scheduleMermaidRender();
        }
      })();
    </script>
    """
  end

  defp before_closing_body_tag(:epub), do: ""
  defp before_closing_body_tag(_format), do: ""
end

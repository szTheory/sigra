defmodule Sigra.Admin.ComponentsTest do
  use ExUnit.Case, async: true
  @endpoint nil
  import Phoenix.LiveViewTest
  alias Sigra.Admin.Components

  # ---------------------------------------------------------------------------
  # Golden module attributes (D-11)
  #
  # Each golden is captured from the ORIGINAL defp/inline markup output in the
  # live views (characterization fidelity — not authored from the new component).
  # The 7 strict goldens reproduce bytes that the original markup would produce
  # with the same fixed literal assigns.
  #
  # Strict byte-equal goldens (7): stat_link, task_card, summary_chip,
  # applied_chip, empty_state, page_back, scope_ribbon.
  #
  # Full target golden (1): notice — target sg-notice form (D-07/D-12),
  # deliberately ≠ current sg-list-row call sites.
  #
  # Byte-equal goldens for audit_row (2): compact variant (show_detail=false,
  # show_codes=false) and full variant (show_detail=true, show_codes=true).
  # Fixed inserted_at: ~U[2026-06-04 12:30:00Z] → renders "2026-06-04 12:30".
  # With @class=nil the root <article> emits a trailing space on its class
  # attribute (Phoenix joins ["sg-list-row sg-stack sg-stack--2", nil] as
  # "sg-list-row sg-stack sg-stack--2 "), exactly as @applied_chip_golden shows.
  #
  # D-13: NO mneme / auto_assert / snapshot library. Literal == strings only.
  # Each assertion carries a component-naming, contract-citing,
  # do-not-re-record drift message.
  # ---------------------------------------------------------------------------

  # stat_link — original defp metric_link/1 from index_live.ex:118-125
  # Fixed assigns: label: "Total users", value: 1234, href: "/admin/users"
  @stat_link_golden "<a href=\"/admin/users\" class=\"sg-metric-link \">\n  <span class=\"sg-metric-link__label\">Total users</span>\n  <span class=\"sg-metric-link__value\">1234</span>\n</a>"

  # task_card — original defp task_card/1 from index_live.ex:132-144
  # Fixed assigns: title/body/href/action
  @task_card_golden "<article class=\"sg-card sg-card-hover sg-stack sg-stack--3 \">\n  <div class=\"sg-stack sg-stack--2\">\n    <h2 class=\"sg-section-heading\">Invite your team</h2>\n    <p class=\"sg-section-copy\">Add teammates.</p>\n  </div>\n  <div class=\"sg-cluster\">\n    <a href=\"/admin/users/invite\" class=\"sg-btn sg-btn--primary\">Send invitations</a>\n  </div>\n</article>"

  # summary_chip — original defp summary_chip/1 from users_index_live.ex:336-343
  # Fixed assigns: label: "MFA enabled", value: 7
  @summary_chip_golden "<div class=\"sg-metric \">\n  <dt>MFA enabled</dt>\n  <dd>7</dd>\n</div>"

  # applied_chip — original inline markup from users_index_live.ex:168-178
  # Fixed assigns: label: "Active", remove_href: "/admin/users?status="
  @applied_chip_golden "<span class=\"sg-applied-chip \">\n  <span>Active</span>\n  <a class=\"sg-applied-chip__remove\" href=\"/admin/users?status=\" aria-label=\"Remove filter Active\">\n    <span aria-hidden=\"true\">&times;</span>\n    <span class=\"sr-only\">remove</span>\n  </a>\n</span>"

  # empty_state — component-local contract copy from Phase 187 UI-SPEC.
  # Fixed assigns: title: "No users found"; inner_block with fixed literal body.
  # NOTE: inner_block returns a raw string which is HTML-escaped by render_slot/1.
  @empty_state_golden "<div class=\"sg-empty-state sg-stack sg-stack--3 \">\n  <p class=\"sg-empty-state__title\">No users found</p>\n  Try adjusting your filters.\n</div>"

  # page_back — original inline <a> from user_show_live.ex:91-93
  # Fixed assigns: return_to: "/admin/users", label: "Back to users"
  @page_back_golden "<a class=\"sg-btn sg-btn--ghost sg-btn--sm \" href=\"/admin/users\">\n  <span aria-hidden=\"true\">&larr;</span> Back to users\n</a>"

  # scope_ribbon — original inline <span> from user_show_live.ex:94
  # Fixed assigns: copy: "Platform admin"
  @scope_ribbon_golden "<span class=\"sg-scope-ribbon sg-muted sg-text-sm \">Platform admin</span>"

  # notice — TARGET sg-notice form (D-07/D-12), deliberately ≠ current sg-list-row.
  # The original call site (user_show_live.ex:131-133) uses sg-list-row with string tone.
  # summary_alert/1 (user_show_live.ex:488-504) returns {"risk", msg} — tone is a STRING.
  # In HEEx attribute position, atom :risk renders as "risk", so data-tone="risk" matches.
  # The notice component ships sg-notice (pixel-neutral — sg-notice is a byte-clone of
  # sg-list-row per app.css:945-993, Phase 154 intent).
  @notice_golden "<div class=\"sg-notice \" data-tone=\"risk\">\n  <div class=\"sg-text-sm\">Locked — review active sessions with Manage sessions.</div>\n</div>"

  # notice_link — inline notice action link. It is intentionally an underlined
  # native anchor, not a button-looking split action.
  # Structural rendering test — inner_block text is arbitrary; copy hygiene is
  # out of scope here (test files are excluded from the glossary drift guard).
  @notice_link_golden "<a href=\"/admin/users?needs_review=true\" class=\"sg-notice__action \">\n  Review users\n</a>"

  # ---------------------------------------------------------------------------
  # audit_row goldens (D-10, D-11) — Phase 158, Plan 01
  #
  # Compact variant (show_detail=false, show_codes=false):
  #   Characterization source: user_show_live.ex recent-audit block (~:264-272).
  #   Fixed row: outcome="success", action_badge=nil → audit_tone=nil → data-tone omitted.
  #   Root class: "sg-list-row sg-stack sg-stack--2 " (trailing space, @class=nil house convention).
  #   Timestamp: ~U[2026-06-04 12:30:00Z] → timestamp/1 button carrying the ISO
  #   copy payload and the seconds-bearing UTC display ("2026-06-04 12:30:00").
  #
  # Full variant (show_detail=true, show_codes=true):
  #   Cross-actor row: action_badge="Impersonation", outcome="success" → audit_tone="info".
  #   Shows Actor/Effective-user lines and id/action code lines.
  #
  # Tone golden (D-10): risk row → data-tone="risk"; cross-actor badge → data-tone="info";
  # success → omitted. An admin.impersonation.* row carries its label alone and no tone,
  # because its label already names impersonation.
  # ---------------------------------------------------------------------------

  # Compact: success row, no badge, show_detail=false, show_codes=false
  @audit_row_compact_golden "<article class=\"sg-list-row sg-stack sg-stack--2 \">\n  <div class=\"sg-cluster sg-cluster--2\">\n    \n    <span class=\"sg-status-pill\">Impersonation started</span>\n    \n    \n  </div>\n  <span class=\"sg-muted sg-text-sm\">admin@example.com</span>\n  \n  \n  <button type=\"button\" class=\"sg-timestamp sg-muted sg-text-xs sg-nowrap\" data-copy=\"2026-06-04T12:30:00Z\" data-utc=\"2026-06-04T12:30:00Z\" aria-describedby=\"sg-timestamp-copy-hint\">\n  <time datetime=\"2026-06-04T12:30:00Z\">2026-06-04 12:30:00</time>\n</button>\n\n  \n  \n</article>"

  # Full: cross-actor row, badge="Impersonation", show_detail=true, show_codes=true
  @audit_row_full_golden "<article class=\"sg-list-row sg-stack sg-stack--2 \" data-tone=\"info\">\n  <div class=\"sg-cluster sg-cluster--2\">\n    \n    <span class=\"sg-status-pill\" data-tone=\"info\">Session Create</span>\n    <span class=\"sg-status-pill\" data-tone=\"info\">Impersonation</span>\n    \n  </div>\n  <span class=\"sg-muted sg-text-sm\">admin@example.com acting as user@example.com</span>\n  <span class=\"sg-muted sg-text-sm\">Actor: admin@example.com</span>\n  <span class=\"sg-muted sg-text-sm\">Effective user: user@example.com</span>\n  <button type=\"button\" class=\"sg-timestamp sg-muted sg-text-xs sg-nowrap\" data-copy=\"2026-06-04T12:30:00Z\" data-utc=\"2026-06-04T12:30:00Z\" aria-describedby=\"sg-timestamp-copy-hint\">\n  <time datetime=\"2026-06-04T12:30:00Z\">2026-06-04 12:30:00</time>\n</button>\n\n  <code class=\"sg-code\" data-copy=\"uuid-5678\" title=\"Click to copy\">uuid-5678</code>\n  <code class=\"sg-code\" data-copy=\"session.create\" title=\"Click to copy\">session.create</code>\n</article>"

  # Fixed rows for audit_row tests
  @compact_row %{
    id: "uuid-1234",
    inserted_at: ~U[2026-06-04 12:30:00Z],
    action: "admin.impersonation.start",
    action_label: "Impersonation started",
    action_badge: nil,
    actor_label: "admin@example.com",
    effective_user_label: "user@example.com",
    actor_summary: "admin@example.com",
    outcome: "success"
  }

  @impersonation_row %{
    id: "uuid-5678",
    inserted_at: ~U[2026-06-04 12:30:00Z],
    action: "session.create",
    action_label: "Session Create",
    action_badge: "Impersonation",
    actor_label: "admin@example.com",
    effective_user_label: "user@example.com",
    actor_summary: "admin@example.com acting as user@example.com",
    outcome: "success"
  }

  @impersonation_event_row %{
    id: "uuid-7777",
    inserted_at: ~U[2026-06-04 12:30:00Z],
    action: "admin.impersonation.start",
    action_label: "Impersonation started",
    action_badge: nil,
    actor_label: "admin@example.com",
    effective_user_label: "user@example.com",
    actor_summary: "admin@example.com acting as user@example.com",
    outcome: "success"
  }

  @failure_row %{
    id: "uuid-9999",
    inserted_at: ~U[2026-06-04 12:30:00Z],
    action: "auth.login.failure",
    action_label: "Login failed",
    action_badge: nil,
    actor_label: "user@example.com",
    effective_user_label: "user@example.com",
    actor_summary: "user@example.com",
    outcome: "failure"
  }

  # ---------------------------------------------------------------------------
  # Strict byte-equal assertions (7) — D-11
  # ---------------------------------------------------------------------------

  test "stat_link renders original metric_link bytes faithfully" do
    html =
      render_component(&Components.stat_link/1,
        label: "Total users",
        value: 1234,
        href: "/admin/users"
      )

    assert html == @stat_link_golden,
           "stat_link drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "task_card renders original task_card bytes faithfully" do
    html =
      render_component(&Components.task_card/1,
        title: "Invite your team",
        body: "Add teammates.",
        href: "/admin/users/invite",
        action: "Send invitations"
      )

    assert html == @task_card_golden,
           "task_card drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "summary_chip renders original summary_chip bytes faithfully" do
    html =
      render_component(&Components.summary_chip/1,
        label: "MFA enabled",
        value: 7
      )

    assert html == @summary_chip_golden,
           "summary_chip drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "summary_chip renders enhanced read-only posture metric with help" do
    html =
      render_component(&Components.summary_chip/1,
        id: "users-metric-mfa",
        icon: "mfa",
        label: "MFA enrolled",
        value: 42,
        value_unit: "%",
        value_suffix: "MFA coverage",
        subvalue: "7 users with MFA",
        help:
          "These users have multifactor authentication enabled. Higher coverage lowers account takeover risk.",
        tone: "ok"
      )

    assert html =~ ~s(id="users-metric-mfa")
    assert html =~ ~s(data-tone="ok")
    assert html =~ ~s(data-sg-metric-enhanced="true")
    assert html =~ ~s(data-sg-metric-has-subvalue="true")
    assert html =~ ~s(data-sg-metric-help-root="true")
    assert html =~ ~s(tabindex="0")
    assert html =~ ~s(aria-describedby="users-metric-mfa-help")
    assert html =~ ~s(class="sg-metric__icon")
    assert html =~ ~s(data-icon="mfa")
    assert html =~ ~s(class="sg-metric__icon-text")
    assert html =~ "MFA"
    refute html =~ ~s(class="sg-metric__icon-svg")
    refute html =~ ~s(<path)
    assert html =~ ~s(class="sg-metric__unit")
    assert html =~ ~s(class="sg-metric__caption")
    assert html =~ "MFA enrolled"
    assert html =~ "42"
    assert html =~ "MFA coverage"
    assert html =~ "7 users with MFA"
    refute html =~ "sg-metric__value-suffix"
    assert html =~ ~s(class="sg-metric__help")
    assert html =~ ~s(role="tooltip")

    assert html =~
             "These users have multifactor authentication enabled. Higher coverage lowers account takeover risk."

    refute html =~ ~s(type="button")
    refute html =~ "sg-metric__help-trigger"
    refute html =~ "?"
    refute html =~ "<a"
  end

  test "summary_chip help defaults closed" do
    html =
      render_component(&Components.summary_chip/1,
        id: "users-metric-mfa",
        icon: "mfa",
        label: "MFA enrolled",
        value: 42,
        value_suffix: "MFA coverage",
        help: "These users have multifactor authentication enabled."
      )

    assert html =~ ~s(data-sg-metric-help-root="true")
    assert html =~ ~s(id="users-metric-mfa-help")
    assert html =~ ~s(id="users-metric-mfa-help" class="sg-metric__help" hidden)
    assert html =~ ~s(role="tooltip")
    refute html =~ ~s(data-help-open="true")
  end

  test "summary_chip open renders deterministic help evidence" do
    html =
      render_component(&Components.summary_chip/1,
        id: "users-metric-mfa",
        icon: "mfa",
        label: "MFA enrolled",
        value: 42,
        value_suffix: "MFA coverage",
        help: "These users have multifactor authentication enabled.",
        open: true
      )

    assert html =~ ~s(data-sg-metric-help-root="true")
    assert html =~ ~s(data-help-open="true")
    assert html =~ ~s(id="users-metric-mfa-help")
    assert html =~ ~s(class="sg-metric__help")
    assert html =~ ~s(role="tooltip")
    refute html =~ ~s(class="sg-metric__help" hidden)
  end

  test "summary_chip renders plain check icon without an inner circle" do
    html =
      render_component(&Components.summary_chip/1,
        id: "users-metric-confirmed",
        icon: "check",
        label: "Confirmed users",
        value: 8,
        value_suffix: "confirmed"
      )

    assert html =~ ~s(data-icon="check")
    assert html =~ ~s(d="m6.75 12.25 3.5 3.5 7-8")
    refute html =~ ~s(d="M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z")
    refute html =~ ~s(data-icon="check-circle")
  end

  test "summary_chip renders simple sparkles icon for new metrics" do
    html =
      render_component(&Components.summary_chip/1,
        id: "overview-metric-new-users",
        icon: "sparkles",
        label: "New users",
        value: 12,
        value_suffix: "new this week"
      )

    assert html =~ ~s(data-icon="sparkles")

    assert html =~
             ~s(d="M12 3.75 13.8 9.7 19.75 12 13.8 14.3 12 20.25 10.2 14.3 4.25 12 10.2 9.7 12 3.75Z")

    refute html =~ ~s(data-icon="calendar-plus")
    refute html =~ ~s(d="M6.75 3v3")
  end

  test "applied_chip renders original inline applied chip bytes faithfully" do
    html =
      render_component(&Components.applied_chip/1,
        label: "Active",
        remove_href: "/admin/users?status="
      )

    assert html == @applied_chip_golden,
           "applied_chip drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "applied_chip remove link keeps explicit accessible remove label" do
    html =
      render_component(&Components.applied_chip/1,
        label: "Role: Admin",
        remove_href: "/admin/users?role="
      )

    assert html =~ ~s(aria-label="Remove filter Role: Admin")
    assert html =~ ~s(<span aria-hidden="true">&times;</span>)
    assert html =~ ~s(class="sg-applied-chip__remove")
    assert html =~ ~s(href="/admin/users?role=")
  end

  describe "status_mark/1" do
    test "keeps each runtime status word visible without style classes" do
      for {status, label} <- [
            {:active, "Active"},
            {:unconfirmed, "Unconfirmed"},
            {:locked, "Locked"},
            {:deleting, "Deletion scheduled"},
            {:deleted, "Deleted"}
          ] do
        html = render_component(&Components.status_mark/1, status: status)
        classless_html = Regex.replace(~r/\sclass="[^"]*"/, html, "")
        visible_text = classless_html |> String.replace(~r/<[^>]+>/, "") |> String.trim()

        assert html =~ ~s(data-status="#{status}")
        assert visible_text == label
      end
    end

    test "derives one status from persisted fields in the documented precedence" do
      now = ~U[2026-06-04 12:30:00Z]
      lockout_opts = [threshold: 5, duration: 900, now: now]

      assert Components.status_for_user(%{
               deleted_at: now,
               scheduled_deletion_at: now,
               locked_at: now,
               confirmed_at: nil
             }) == :deleting

      assert Components.status_for_user(
               %{
                 deleted_at: nil,
                 locked_at: now,
                 confirmed_at: nil,
                 failed_login_attempts: 5
               },
               lockout_opts
             ) == :locked

      assert Components.status_for_user(%{deleted_at: nil, locked_at: nil, confirmed_at: nil}) ==
               :unconfirmed

      assert Components.status_for_user(%{deleted_at: nil, locked_at: nil, confirmed_at: now}) ==
               :active
    end

    test "marks finalized deletion when an adopter schema has no scheduled-deletion field" do
      now = ~U[2026-06-04 12:30:00Z]

      assert Components.status_for_user(%{deleted_at: now, locked_at: nil, confirmed_at: now}) ==
               :deleted
    end

    test "derives locked status from the canonical lockout window" do
      now = ~U[2026-06-04 12:30:00Z]
      opts = [threshold: 5, duration: 900, now: now]

      active_lock = %{
        deleted_at: nil,
        scheduled_deletion_at: nil,
        confirmed_at: nil,
        failed_login_attempts: 5,
        locked_at: ~U[2026-06-04 12:25:00Z]
      }

      expired_lock = %{active_lock | locked_at: ~U[2026-06-04 12:14:59Z]}
      scheduled_delete = %{expired_lock | deleted_at: now, scheduled_deletion_at: now}
      finalized_delete = %{expired_lock | deleted_at: now, scheduled_deletion_at: nil}

      assert Components.status_for_user(active_lock, opts) == :locked
      assert Components.status_for_user(expired_lock, opts) == :unconfirmed
      assert Components.status_for_user(%{expired_lock | confirmed_at: now}, opts) == :active
      assert Components.status_for_user(scheduled_delete, opts) == :deleting
      assert Components.status_for_user(finalized_delete, opts) == :deleted
    end
  end

  test "empty_state renders contract empty state copy faithfully" do
    html =
      render_component(&Components.empty_state/1,
        title: "No users found",
        inner_block: [%{inner_block: fn _, _ -> "Try adjusting your filters." end}]
      )

    assert html == @empty_state_golden,
           "empty_state drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "page_back renders original inline page back anchor bytes faithfully" do
    html =
      render_component(&Components.page_back/1,
        return_to: "/admin/users",
        label: "Back to users"
      )

    assert html == @page_back_golden,
           "page_back drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "page_back keeps hidden arrow glyph and descriptive text" do
    html =
      render_component(&Components.page_back/1,
        return_to: "/admin/users",
        label: "Back to users"
      )

    assert html =~ ~s(<span aria-hidden="true">&larr;</span> Back to users)
    assert html =~ ~s(href="/admin/users")
    refute html =~ ~s(aria-label=)
  end

  test "action-family shipped CSS exposes required L1 state hooks" do
    css = File.read!("priv/templates/sigra.install/admin/sigra_admin.css")

    assert Regex.match?(
             ~r/@media \(hover: hover\) and \(pointer: fine\) \{[\s\S]*\.sg-card-hover:hover[\s\S]*\}/,
             css
           ),
           "task_card hover lift must stay pointer-gated"

    assert css =~ ".sg-applied-chip__remove:focus-visible",
           "applied_chip remove affordance must expose focus-visible styling"

    assert css =~ ".sg-applied-chip__remove:active",
           "applied_chip remove affordance must expose active styling"

    refute css =~ ~r/transition:\s*all/,
           "action-family CSS must use exact-property transitions"
  end

  test "scope_ribbon renders original inline scope span bytes faithfully" do
    html =
      render_component(&Components.scope_ribbon/1,
        copy: "Platform admin"
      )

    assert html == @scope_ribbon_golden,
           "scope_ribbon drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "scope_ribbon default markup stays static body copy" do
    html =
      render_component(&Components.scope_ribbon/1,
        copy: "Viewing all organizations"
      )

    assert html =~ ~s(<span class="sg-scope-ribbon sg-muted sg-text-sm ")
    refute html =~ ~s(href=)
    refute html =~ ~s(role="link")
    refute html =~ ~s(tabindex=)
  end

  # ---------------------------------------------------------------------------
  # Full target golden assertion (1) — notice — D-12
  # ---------------------------------------------------------------------------

  test "notice renders target sg-notice form with string-equivalent tone" do
    html =
      render_component(&Components.notice/1,
        tone: :risk,
        inner_block: [
          %{inner_block: fn _, _ -> "Locked — review active sessions with Manage sessions." end}
        ]
      )

    assert html == @notice_golden,
           "notice drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "notice omits live-region role by default and permits explicit opt-in" do
    html =
      render_component(&Components.notice/1,
        tone: :warn,
        inner_block: [
          %{inner_block: fn _, _ -> "Password reset email delivery delayed." end}
        ]
      )

    refute html =~ ~s(role="alert")
    refute html =~ ~s(role="status")

    opt_in_html =
      render_component(&Components.notice/1,
        tone: :info,
        role: "status",
        inner_block: [
          %{inner_block: fn _, _ -> "Impersonation session active." end}
        ]
      )

    assert opt_in_html =~ ~s(role="status")
  end

  test "notice_link renders native inline notice action link" do
    html =
      render_component(&Components.notice_link/1,
        href: "/admin/users?needs_review=true",
        inner_block: [%{inner_block: fn _, _ -> "Review users" end}]
      )

    assert html == @notice_link_golden,
           "notice_link drifted — see admin-design-contract.md; keep notice actions inline"
  end

  test "content-status shipped CSS exposes required L1 state hooks" do
    css = File.read!("priv/templates/sigra.install/admin/sigra_admin.css")

    [_, notice_block] = Regex.run(~r/\.sg-notice\s*\{([^}]*)\}/, css)

    assert Regex.match?(~r/transition:\s*var\(--sg-transition-tone\)/, notice_block),
           "notice tone changes must use the shared exact-property tone transition"

    for tone <- ~w(ok warn risk info) do
      assert css =~ ~s(.sg-notice[data-tone="#{tone}"]),
             "notice must expose #{tone} tone styling"
    end

    assert css =~ ".sg-notice__action:hover"
    assert css =~ ".sg-notice__action:focus-visible"
    assert css =~ ".sg-notice__action:active"

    [_, scope_ribbon_block] = Regex.run(~r/\.sg-scope-ribbon\s*\{([^}]*)\}/, css)
    refute scope_ribbon_block =~ "transition"
    refute scope_ribbon_block =~ "animation"

    refute css =~ ~r/transition:\s*all/,
           "content/status CSS must use exact-property transitions"
  end

  test "field_help renders accessible label-adjacent tooltip control" do
    html =
      render_component(&Components.field_help/1,
        id: "branding-logo-url-help",
        label: "Logo URL",
        inner_block: [
          %{
            inner_block: fn _, _ ->
              "Shown on generated auth screens and email headers when set."
            end
          }
        ]
      )

    assert html =~ ~s(class="sg-field-help ")
    assert html =~ ~s(data-sg-field-help-root="true")
    assert html =~ ~s(type="button")
    assert html =~ ~s(class="sg-field-help__trigger")
    assert html =~ ~s(aria-label="Help: Logo URL")
    assert html =~ ~s(aria-controls="branding-logo-url-help")
    assert html =~ ~s(aria-describedby="branding-logo-url-help")
    assert html =~ ~s(aria-expanded="false")
    assert html =~ ~s(data-sg-field-help-trigger="true")
    assert html =~ ~s(id="branding-logo-url-help")
    assert html =~ ~s(class="sg-field-help__panel")
    assert html =~ ~s(role="tooltip")
    assert html =~ "hidden"
    assert html =~ "Shown on generated auth screens and email headers when set."
    refute html =~ ~s(title=)
    refute html =~ "<a"
  end

  test "field_help open renders deterministic help evidence" do
    html =
      render_component(&Components.field_help/1,
        id: "branding-logo-url-help",
        label: "Logo URL",
        open: true,
        inner_block: [
          %{
            inner_block: fn _, _ ->
              "Shown on generated auth screens and email headers when set."
            end
          }
        ]
      )

    assert html =~ ~s(class="sg-field-help ")
    assert html =~ ~s(data-sg-field-help-root="true")
    assert html =~ ~s(data-help-open="true")
    assert html =~ ~s(aria-expanded="true")
    assert html =~ ~s(id="branding-logo-url-help")
    assert html =~ ~s(class="sg-field-help__panel")
    assert html =~ ~s(role="tooltip")
    refute html =~ ~s(role="tooltip" hidden)
  end

  # ---------------------------------------------------------------------------
  # Structural assertions (2) — stat, skeleton — D-12
  # ---------------------------------------------------------------------------

  test "stat renders read-only KPI with sg-metric* classes, no <a>, no sg-stat" do
    html =
      render_component(&Components.stat/1,
        label: "Active sessions",
        value: 42
      )

    assert html =~ "sg-metric",
           "stat drifted: required sg-metric* class missing — see admin-design-contract.md; do not re-record Playwright baselines"

    refute html =~ "<a",
           "stat drifted: must not render an <a> element — see admin-design-contract.md; do not re-record Playwright baselines"

    refute html =~ "sg-stat",
           "stat drifted: must not use invented sg-stat class — see admin-design-contract.md; do not re-record Playwright baselines"

    refute html =~ "tabindex",
           "stat drifted: read-only KPI must not become keyboard-focusable"

    refute html =~ "href=",
           "stat drifted: read-only KPI must not expose navigation attributes"

    refute html =~ "sg-card-hover",
           "stat drifted: read-only KPI must not expose hover-lift affordance"
  end

  test "metrics and help shipped CSS exposes required L1 state hooks" do
    css = File.read!("priv/templates/sigra.install/admin/sigra_admin.css")

    assert Regex.match?(
             ~r/@media \(hover: hover\) and \(pointer: fine\) \{[\s\S]*\.sg-metric-link:hover[\s\S]*\}/,
             css
           ),
           "stat_link hover state must stay pointer-gated"

    assert css =~ ".sg-metric-link:active",
           "stat_link must expose a visible active state"

    assert css =~ "transform var(--sg-motion-fast) var(--sg-ease)",
           "stat_link transition must name exact properties, including transform"

    assert css =~ "--sg-transition-tooltip",
           "summary_chip and field_help tooltip panels must use the tooltip transition token"

    assert css =~ ".sg-metric__help",
           "summary_chip help panel CSS must ship from sigra_admin.css"

    assert css =~ ".sg-field-help__panel",
           "field_help panel CSS must ship from sigra_admin.css"
  end

  test "skeleton renders loading placeholder with sg-skeleton class" do
    html = render_component(&Components.skeleton/1, [])

    assert html =~ "sg-skeleton",
           "skeleton drifted: required sg-skeleton class missing — see admin-design-contract.md; do not re-record Playwright baselines"

    refute html =~ ~s(aria-busy=),
           "skeleton itself must stay decorative; busy state belongs on the containing region"
  end

  test "loading and audit shipped CSS exposes required L1 state hooks" do
    css = File.read!("priv/templates/sigra.install/admin/sigra_admin.css")

    assert css =~ ".sg-skeleton::after"

    assert Regex.match?(
             ~r/@keyframes sg-skeleton-shimmer \{[\s\S]*transform:\s*translateX\(100%\)/,
             css
           ),
           "skeleton shimmer must animate transform only"

    assert Regex.match?(
             ~r/@media \(prefers-reduced-motion: reduce\) \{[\s\S]*animation-duration:\s*0\.01ms !important/,
             css
           ),
           "reduced motion must strip active skeleton shimmer movement"

    assert css =~ ".sg-status-pill[data-tone]::before",
           "audit status pills must expose a non-color glyph cue"

    assert css =~ ".sg-code",
           "audit rows with code evidence must use shipped code styling"

    refute css =~ ~r/transition:\s*all/,
           "loading/audit CSS must use exact-property transitions"
  end

  # ---------------------------------------------------------------------------
  # audit_row byte-equal golden assertions (2) — D-11 / Phase 158-01
  # ---------------------------------------------------------------------------

  test "audit_row compact variant renders characterization bytes faithfully" do
    html = render_component(&Components.audit_row/1, row: @compact_row)

    assert html == @audit_row_compact_golden,
           "audit_row compact drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "audit_row full variant (show_detail + show_codes) renders expected bytes" do
    html =
      render_component(&Components.audit_row/1,
        row: @impersonation_row,
        show_detail: true,
        show_codes: true
      )

    assert html == @audit_row_full_golden,
           "audit_row full drifted — see admin-design-contract.md; do not re-record Playwright baselines"
  end

  test "audit_row renders one pill and no tone for an impersonation event row" do
    html =
      render_component(&Components.audit_row/1,
        row: @impersonation_event_row,
        show_detail: true
      )

    refute html =~ "data-tone",
           "an admin.impersonation.* row must carry its label alone, without an info tone"

    assert length(Regex.scan(~r/<span class="sg-status-pill"/, html)) == 1,
           "an admin.impersonation.* row must render exactly one status pill"

    refute html =~ ">Impersonation</span>",
           "an admin.impersonation.* row must not repeat its label in a second badge"
  end

  # ---------------------------------------------------------------------------
  # audit_row tone-mapping golden (D-10) — single source of truth
  # ---------------------------------------------------------------------------

  test "audit_row tone-mapping: failure outcome yields data-tone=risk" do
    html = render_component(&Components.audit_row/1, row: @failure_row)

    assert html =~ ~s(data-tone="risk"),
           "audit_row tone drifted: failure row must carry data-tone=\"risk\" — do not re-record Playwright baselines"
  end

  test "audit_row tone-mapping: impersonation (action_badge present) yields data-tone=info" do
    html = render_component(&Components.audit_row/1, row: @impersonation_row)

    assert html =~ ~s(data-tone="info"),
           "audit_row tone drifted: impersonation row must carry data-tone=\"info\" — do not re-record Playwright baselines"
  end

  test "audit_row tone-mapping: plain success row yields no data-tone attribute" do
    html = render_component(&Components.audit_row/1, row: @compact_row)

    refute html =~ "data-tone",
           "audit_row tone drifted: success row must not carry data-tone — do not re-record Playwright baselines"
  end

  # ---------------------------------------------------------------------------
  # timestamp rendering through audit_row — the single datetime helper
  # ---------------------------------------------------------------------------

  test "audit_row timestamp: %DateTime renders seconds-bearing UTC text and ISO copy payload" do
    row = Map.put(@compact_row, :inserted_at, ~U[2026-06-04 12:30:00Z])
    html = render_component(&Components.audit_row/1, row: row)

    assert html =~ ~s(data-utc="2026-06-04T12:30:00Z"),
           "timestamp drifted: audit_row must carry the full-precision ISO-8601 UTC value"

    assert html =~ "2026-06-04 12:30:00",
           "timestamp drifted: audit_row must render YYYY-MM-DD HH:MM:SS"

    refute html =~ "12:30 PM",
           "timestamp drifted: the display must be a 24-hour clock"
  end

  test "audit_row timestamp: %NaiveDateTime is treated as UTC" do
    row = Map.put(@compact_row, :inserted_at, ~N[2026-06-04 12:30:00])
    html = render_component(&Components.audit_row/1, row: row)

    assert html =~ ~s(data-utc="2026-06-04T12:30:00Z"),
           "timestamp drifted: a NaiveDateTime must be treated as UTC"

    assert html =~ "2026-06-04 12:30:00",
           "timestamp drifted: a NaiveDateTime must render the seconds-bearing UTC text"
  end

  test "audit_row timestamp: nil renders the em dash with no copy attributes" do
    row = Map.put(@compact_row, :inserted_at, nil)
    html = render_component(&Components.audit_row/1, row: row)

    assert html =~ "—",
           "timestamp drifted: nil must render the em dash placeholder"

    refute html =~ "data-copy",
           "timestamp drifted: nil must not carry a copy payload"

    refute html =~ "data-utc",
           "timestamp drifted: nil must not carry data-utc"
  end

  test "audit_row timestamp: wrong type raises ArgumentError (no silent swallow)" do
    row = Map.put(@compact_row, :inserted_at, ~D[2026-06-04])

    assert_raise ArgumentError, fn ->
      render_component(&Components.audit_row/1, row: row)
    end
  end

  test "rendered audit rows carry no zone suffix and no 12-hour clock" do
    for row <- [@compact_row, @impersonation_row, @impersonation_event_row, @failure_row] do
      html =
        render_component(&Components.audit_row/1,
          row: row,
          show_detail: true,
          show_codes: true
        )

      refute html =~ ~r/\b(?:UTC|GMT)\b/,
             "audit_row drifted: no timestamp may print a zone suffix inline"

      refute html =~ ~r/\b\d{1,2}:\d{2}(?::\d{2})?\s?[AP]M\b/,
             "audit_row drifted: no timestamp may print a 12-hour clock"
    end

    html = render_component(&Components.audit_table_row/1, row: @compact_row)
    refute html =~ ~r/\b(?:UTC|GMT)\b/, "audit_table_row drifted: no zone suffix inline"

    refute html =~ ~r/\b\d{1,2}:\d{2}(?::\d{2})?\s?[AP]M\b/,
           "audit_table_row drifted: no 12-hour clock"
  end

  test "audit pagination renders a non-link Previous control at the first cursor page" do
    html =
      render_component(&Components.audit_pagination_nav/1,
        meta: %{current_page: 1, previous_page: nil, next_page: "next-cursor"},
        prev_href: "/admin/audit?cursor=previous-cursor",
        next_href: "/admin/audit?cursor=next-cursor"
      )

    assert html =~
             ~s(<span class="sg-btn sg-btn--secondary sg-btn--icon is-disabled" aria-disabled="true">)

    refute html =~ ~s(href="/admin/audit?cursor=previous-cursor")
    assert html =~ ~s(href="/admin/audit?cursor=next-cursor")
  end

  test "audit pagination renders a non-link Next control at the last cursor page" do
    html =
      render_component(&Components.audit_pagination_nav/1,
        meta: %{current_page: 2, previous_page: "previous-cursor", next_page: nil},
        prev_href: "/admin/audit?cursor=previous-cursor",
        next_href: "/admin/audit?cursor=next-cursor"
      )

    assert html =~
             ~s(<span class="sg-btn sg-btn--secondary sg-btn--icon is-disabled" aria-disabled="true">)

    assert html =~ ~s(href="/admin/audit?cursor=previous-cursor")
    refute html =~ ~s(href="/admin/audit?cursor=next-cursor")
  end

  test "timestamp preserves fractional precision in every ISO attribute" do
    for {value, iso} <- [
          {~U[2026-05-14 07:10:13.123456Z], "2026-05-14T07:10:13.123456Z"},
          {~N[2026-05-14 07:10:13.654321], "2026-05-14T07:10:13.654321Z"},
          {~N[2026-05-14 07:10:13.120], "2026-05-14T07:10:13.120Z"}
        ] do
      html = render_component(&Components.timestamp/1, value: value)
      assert html =~ ~s(data-copy="#{iso}")
      assert html =~ ~s(data-utc="#{iso}")
      assert html =~ ~s(<time datetime="#{iso}">2026-05-14 07:10:13</time>)
    end
  end

  test "timestamp renders equivalent offsets as the same UTC instant" do
    utc = ~U[2025-02-02 14:07:00.120Z]
    plus_two = %{utc | hour: 16, utc_offset: 7_200, time_zone: "UTC+02", zone_abbr: "+02"}
    minus_five = %{utc | hour: 9, utc_offset: -18_000, time_zone: "UTC-05", zone_abbr: "-05"}

    for value <- [utc, plus_two, minus_five] do
      html = render_component(&Components.timestamp/1, value: value)

      assert html =~ ~s(data-utc="2025-02-02T14:07:00.120Z"),
             "timestamp drifted: every offset must copy the same UTC instant"

      assert html =~ "2025-02-02 14:07:00",
             "timestamp drifted: every offset must display the same UTC instant"
    end
  end

  test "timestamp keeps the em dash placeholder for an unavailable value" do
    html = render_component(&Components.timestamp/1, value: nil)

    assert html =~ "—",
           "timestamp drifted: an unavailable value must render the em dash placeholder"
  end

  # ---------------------------------------------------------------------------
  # timestamp/1 — the single admin datetime contract (SHELL-03/04/05)
  # ---------------------------------------------------------------------------

  test "timestamp derives data-copy, data-utc, <time datetime>, and display from one input" do
    html =
      render_component(&Components.timestamp/1,
        value: ~U[2026-05-14 07:10:13Z],
        class: "sg-text-sm"
      )

    iso = "2026-05-14T07:10:13Z"

    assert html =~ ~s(class="sg-timestamp sg-text-sm"),
           "timestamp drifted: the caller class must merge onto sg-timestamp"

    assert html =~ ~s(data-copy="#{iso}"),
           "timestamp drifted: data-copy must be the full-precision ISO-8601 UTC string"

    assert html =~ ~s(data-utc="#{iso}"),
           "timestamp drifted: data-utc must be the same ISO-8601 string as data-copy"

    assert html =~ ~s(<time datetime="#{iso}">2026-05-14 07:10:13</time>),
           "timestamp drifted: <time datetime> and display text must derive from the same input"

    assert html =~ ~s(aria-describedby="sg-timestamp-copy-hint"),
           "timestamp drifted: the copy hint association must be present"

    refute html =~ "UTC",
           "timestamp drifted: no zone may print inline"

    refute html =~ ~r/\d{1,2}:\d{2}(:\d{2})? [AP]M/,
           "timestamp drifted: the display must be a 24-hour clock"

    refute html =~ "title=",
           "timestamp drifted: title is reserved for the complementary zone, written by the client"
  end

  test "timestamp renders a muted em dash with no copy affordance for nil" do
    html = render_component(&Components.timestamp/1, value: nil)

    assert html =~ "—", "timestamp drifted: nil must render the em dash placeholder"
    refute html =~ "<button", "timestamp drifted: nil must not render a copy button"
    refute html =~ "<time", "timestamp drifted: nil must not render a time element"
    refute html =~ "data-copy", "timestamp drifted: nil must not carry a copy payload"
    refute html =~ "data-utc", "timestamp drifted: nil must not carry data-utc"
    refute html =~ "title=", "timestamp drifted: nil must not carry a title"
  end

  test "timestamp treats a NaiveDateTime as UTC" do
    html = render_component(&Components.timestamp/1, value: ~N[2026-01-15 10:30:00])

    assert html =~ ~s(data-copy="2026-01-15T10:30:00Z"),
           "timestamp drifted: a NaiveDateTime must be treated as UTC"

    assert html =~ ~s(<time datetime="2026-01-15T10:30:00Z">2026-01-15 10:30:00</time>),
           "timestamp drifted: a NaiveDateTime must render the seconds-bearing UTC text"
  end

  test "timestamp raises ArgumentError on a wrong-typed value instead of rendering a blank" do
    assert_raise ArgumentError, ~r/timestamp\/1 expected/, fn ->
      render_component(&Components.timestamp/1, value: ~D[2026-06-04])
    end
  end

  test "audit_table_row renders the Occurred cell through timestamp/1" do
    html = render_component(&Components.audit_table_row/1, row: @compact_row)

    assert html =~ ~s(class="sg-timestamp sg-text-sm"),
           "audit_table_row drifted: the Occurred cell must render through timestamp/1"

    assert html =~ ~s(data-utc="2026-06-04T12:30:00Z"),
           "audit_table_row drifted: the Occurred cell must carry data-utc"

    assert html =~ ~s(<time datetime="2026-06-04T12:30:00Z">2026-06-04 12:30:00</time>),
           "audit_table_row drifted: the Occurred cell must render seconds-bearing UTC text"
  end
end

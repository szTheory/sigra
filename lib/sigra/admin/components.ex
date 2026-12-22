defmodule Sigra.Admin.Components do
  @moduledoc """
  Lib-owned canonical admin component set for Sigra's admin LiveViews.

  Provides stateless `Phoenix.Component` function components that consolidate
  the duplicated admin chrome across LiveViews. Security-critical design and a11y fixes
  propagate to host apps via `mix deps.update` (D-05).

  Each component emits only `sg-*` CSS classes defined by the design contract.

  See the [Admin Design Contract](guides/reference/admin-design-contract.md) for the
  authoritative per-component markup, class, and ARIA specification.

  ## Components

    - `stat_link/1` — Numeric KPI with a nav destination (always `<a>`)
    - `stat/1` — Read-only numeric KPI, no nav
    - `task_card/1` — Verb-first action prompt with CTA
    - `summary_chip/1` — Non-interactive aggregate posture badge
    - `applied_chip/1` — Active filter indicator with remove affordance
    - `empty_state/1` — Dashed centred zero-rows placeholder; `status_mark/1` — User status square with its visible status word
    - `page_back/1` — Single-step back to list
    - `scope_ribbon/1` — Persistent in-body scope indicator
    - `notice/1` — Block-level toned contextual alert
    - `notice_link/1` — Inline notice action link
    - `field_help/1` — Label-adjacent explanatory tooltip trigger
    - `skeleton/1` — Loading-shape placeholder
    - `audit_row/1` — Audit event card (sg-list-row) with unified tone and date formatting
    - `timestamp/1` — The single admin datetime renderer (UTC display, ISO copy payload)
    - `detail_input/1` — Text input field for the auth branding Details panel (D-05)
    - `color_field/1` — Colour picker control for auth branding Light/Dark palettes (D-05)
    - `preview_pair/1` — Login + email preview rail for auth branding panels (D-05)

  """
  use Phoenix.Component

  # ---------------------------------------------------------------------------
  # stat_link/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a numeric KPI stat with a navigation destination (always an `<a>` element).

  ## Examples

      <.stat_link label="Total users" value={1_234} href="/admin/users" />
  """
  attr :href, :string, required: true, doc: "the URL the stat link navigates to"
  attr :label, :string, required: true, doc: "the human-readable KPI label"
  attr :value, :integer, required: true, doc: "the numeric KPI value"
  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  def stat_link(assigns) do
    ~H"""
    <a href={@href} class={["sg-metric-link", @class]} {@rest}>
      <span class="sg-metric-link__label">{@label}</span>
      <span class="sg-metric-link__value">{@value}</span>
    </a>
    """
  end

  # ---------------------------------------------------------------------------
  # stat/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a read-only numeric KPI with no navigation affordance.

  Unlike `stat_link/1`, this component renders no `<a>` element and introduces no
  dedicated component class. It reuses the existing `sg-metric*` utility classes.

  ## Examples

      <.stat label="Active sessions" value={42} />
  """
  attr :label, :string, required: true, doc: "the human-readable KPI label"
  attr :value, :integer, required: true, doc: "the numeric KPI value"
  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  def stat(assigns) do
    ~H"""
    <dl class={["sg-metric", @class]} {@rest}>
      <dt class="sg-metric__label">{@label}</dt>
      <dd class="sg-metric__value">{@value}</dd>
    </dl>
    """
  end

  # ---------------------------------------------------------------------------
  # task_card/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a verb-first action prompt card with a call-to-action link.

  ## Examples

      <.task_card
        title="Invite your team"
        body="Add teammates so they can access the admin panel."
        href="/admin/users/invite"
        action="Send invitations"
      />
  """
  attr :title, :string, required: true, doc: "the card heading"
  attr :body, :string, required: true, doc: "the card description copy"
  attr :href, :string, required: true, doc: "the URL the CTA button navigates to"
  attr :action, :string, required: true, doc: "the CTA button label"
  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  def task_card(assigns) do
    ~H"""
    <article class={["sg-card sg-card-hover sg-stack sg-stack--3", @class]} {@rest}>
      <div class="sg-stack sg-stack--2">
        <h2 class="sg-section-heading">{@title}</h2>
        <p class="sg-section-copy">{@body}</p>
      </div>
      <div class="sg-cluster">
        <a href={@href} class="sg-btn sg-btn--primary">{@action}</a>
      </div>
    </article>
    """
  end

  # ---------------------------------------------------------------------------
  # summary_chip/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a non-interactive aggregate posture badge using definition-list semantics.

  The basic form preserves the original compact `<dt>/<dd>` output. Optional
  icon, value_suffix, subvalue, tone, and help assigns opt into the richer
  posture-summary treatment used by list page headers.

  ## Examples

      <.summary_chip label="MFA enabled" value={7} />
      <.summary_chip
        id="users-metric-mfa"
        icon="mfa"
        label="MFA enrolled"
        value={42}
        value_unit="%"
        value_suffix="MFA coverage"
        subvalue="7 users with MFA"
        help="These users have multifactor authentication enabled. Higher coverage lowers account takeover risk."
      />
  """
  attr :id, :string, default: nil, doc: "optional root id; also seeds the help id"
  attr :label, :string, required: true, doc: "the term / KPI label"
  attr :value, :integer, required: true, doc: "the numeric KPI value"
  attr :group_digits, :boolean, default: false, doc: "show thousands separators in a count"
  attr :icon, :string, default: nil, doc: "optional built-in metric icon name"
  attr :value_unit, :string, default: nil, doc: "optional unit rendered tight against the number"
  attr :value_suffix, :string, default: nil, doc: "optional second-line label for the number"
  attr :subvalue, :string, default: nil, doc: "optional secondary metric context"
  attr :help, :string, default: nil, doc: "optional short explanatory help copy"

  attr :open, :boolean,
    default: false,
    doc: "renders help open for deterministic design-gallery evidence"

  attr :tone, :string, default: nil, doc: "optional metric tone (risk, warn, ok, info)"
  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  def summary_chip(assigns) do
    assigns = assign(assigns, :value_text, summary_value_text(assigns))

    if summary_chip_enhanced?(assigns) do
      assigns =
        assigns
        |> assign(:help_id, summary_chip_help_id(assigns))
        |> assign(:caption, summary_chip_caption(assigns))
        |> assign(:icon_text, summary_icon_text(assigns.icon))

      ~H"""
      <div
        id={@id}
        class={["sg-metric", @class]}
        data-tone={@tone}
        data-sg-metric-enhanced="true"
        data-sg-metric-has-subvalue={if @subvalue, do: "true", else: nil}
        data-sg-metric-help-root={if @help, do: "true", else: nil}
        data-help-open={if @help && @open, do: "true", else: nil}
        tabindex={if @help, do: "0", else: nil}
        aria-describedby={if @help, do: @help_id, else: nil}
        {@rest}
      >
        <dt class="sg-metric__label">
          <span :if={@icon} class="sg-metric__icon" data-icon={@icon} aria-hidden="true">
            <span :if={@icon_text} class="sg-metric__icon-text">{@icon_text}</span>
            <svg
              :if={!@icon_text}
              class="sg-metric__icon-svg"
              viewBox="0 0 24 24"
              fill="none"
              focusable="false"
              aria-hidden="true"
            >
              <path
                :for={path <- summary_icon_paths(@icon)}
                d={path}
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
              />
            </svg>
          </span>
          <span class="sg-metric__label-text">{@label}</span>
        </dt>
        <dd class="sg-metric__value">
          <span class="sg-metric__number">
            {@value_text}<span :if={@value_unit} class="sg-metric__unit">{@value_unit}</span>
          </span>
        </dd>
        <dd class="sg-metric__caption">{@caption}</dd>
        <dd :if={@subvalue} class="sg-metric__subvalue">{@subvalue}</dd>
        <dd :if={@help} id={@help_id} class="sg-metric__help" hidden={!@open}>
          <span role="tooltip">{@help}</span>
        </dd>
      </div>
      """
    else
      ~H"""
      <div id={@id} class={["sg-metric", @class]} {@rest}>
        <dt>{@label}</dt>
        <dd>{@value_text}</dd>
      </div>
      """
    end
  end

  defp summary_value_text(%{value: value, group_digits: true}) do
    value |> Integer.to_string() |> String.replace(~r/\B(?=(?:\d{3})+\b)/, ",")
  end

  defp summary_value_text(%{value: value}), do: value

  defp summary_chip_enhanced?(assigns) do
    Enum.any?(
      [:icon, :value_unit, :value_suffix, :subvalue, :help, :tone],
      &present_assign?(assigns, &1)
    )
  end

  defp present_assign?(assigns, key), do: present_value?(Map.get(assigns, key))
  defp present_value?(value) when value in [nil, ""], do: false
  defp present_value?(_value), do: true

  defp summary_chip_help_id(%{id: id}) when is_binary(id) and id != "", do: id <> "-help"

  defp summary_chip_help_id(%{label: label}) do
    slug =
      label
      |> String.downcase()
      |> String.replace(~r/[^a-z0-9]+/, "-")
      |> String.trim("-")

    "sg-metric-" <> slug <> "-help"
  end

  defp summary_chip_caption(%{value_suffix: value_suffix})
       when is_binary(value_suffix) and value_suffix != "",
       do: value_suffix

  defp summary_chip_caption(%{label: label}), do: label

  defp summary_icon_text("mfa"), do: "MFA"
  defp summary_icon_text(_icon), do: nil

  defp summary_icon_paths("users") do
    [
      "M7.5 11.25a4 4 0 1 0 0-8 4 4 0 0 0 0 8Z",
      "M2.75 21a4.75 4.75 0 0 1 9.5 0",
      "M16.5 10.75a3.25 3.25 0 1 0 0-6.5",
      "M14.75 15.5A4.5 4.5 0 0 1 21.25 21"
    ]
  end

  defp summary_icon_paths("check") do
    [
      "m6.75 12.25 3.5 3.5 7-8"
    ]
  end

  defp summary_icon_paths("check-circle") do
    [
      "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z",
      "m8.75 12.25 2.25 2.25 4.5-5"
    ]
  end

  defp summary_icon_paths("shield-check") do
    [
      "M12 21.5s7.5-4 7.5-10V5.75L12 3 4.5 5.75v5.75c0 6 7.5 10 7.5 10Z",
      "m8.75 12 2.15 2.15 4.35-4.9"
    ]
  end

  defp summary_icon_paths("phone-check") do
    [
      "M9 2.75h6a1.75 1.75 0 0 1 1.75 1.75v15A1.75 1.75 0 0 1 15 21.25H9a1.75 1.75 0 0 1-1.75-1.75v-15A1.75 1.75 0 0 1 9 2.75Z",
      "M10.25 17.75h3.5",
      "m9.75 11.75 1.45 1.45 3.05-3.4"
    ]
  end

  defp summary_icon_paths("fingerprint") do
    [
      "M7 11.25a5 5 0 0 1 10 0v1.25",
      "M9.25 14.75v-3.5a2.75 2.75 0 0 1 5.5 0v2.5",
      "M12 11.25v3.25",
      "M6.25 15.75c.9-1.15 1.25-2.6 1.25-4.5",
      "M9.5 20.75c1.4-1.65 2.25-3.75 2.5-6.25",
      "M14.75 20.25c.85-1.55 1.25-3.35 1.25-5.25",
      "M17.75 16.75c.35-1.4.5-2.85.5-4.25"
    ]
  end

  defp summary_icon_paths("lock") do
    [
      "M7 10.5V8a5 5 0 0 1 10 0v2.5",
      "M5.75 10.5h12.5v9.75H5.75z",
      "M12 15v2"
    ]
  end

  defp summary_icon_paths("clock") do
    [
      "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z",
      "M12 7.5v5l3.25 2"
    ]
  end

  defp summary_icon_paths("sparkles") do
    [
      "M12 3.75 13.8 9.7 19.75 12 13.8 14.3 12 20.25 10.2 14.3 4.25 12 10.2 9.7 12 3.75Z",
      "M18.5 3.75v3",
      "M20 5.25h-3",
      "M5.5 16.75v2.5",
      "M6.75 18H4.25"
    ]
  end

  defp summary_icon_paths("activity") do
    [
      "M3.5 12h3.25l2.1-5 4.3 10 2.1-5H20.5"
    ]
  end

  defp summary_icon_paths(_), do: ["M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z"]

  # ---------------------------------------------------------------------------
  # applied_chip/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders an active-filter indicator with a remove affordance.

  The chip label is displayed inline; the remove link carries an `aria-label` for
  screen readers and a visually hidden fallback. The `&times;` glyph is `aria-hidden`.

  ## Examples

      <.applied_chip label="Active" remove_href="/admin/users?status=" />
  """
  attr :label, :string, required: true, doc: "the filter label shown inside the chip"

  attr :remove_href, :string,
    required: true,
    doc: "the URL to navigate to in order to remove this filter"

  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  def applied_chip(assigns) do
    ~H"""
    <span class={["sg-applied-chip", @class]} {@rest}>
      <span>{@label}</span>
      <a
        class="sg-applied-chip__remove"
        href={@remove_href}
        aria-label={"Remove filter " <> @label}
      >
        <span aria-hidden="true">&times;</span>
        <span class="sr-only">remove</span>
      </a>
    </span>
    """
  end

  @doc "Renders a labeled admin filter input."
  attr :label, :string, required: true
  attr :name, :string, required: true
  attr :value, :string, default: ""
  attr :type, :string, default: "text"
  attr :placeholder, :string, default: nil

  def filter_input(assigns) do
    ~H"""
    <label class="sg-field">
      <span class="sg-field-label">{@label}</span>
      <input name={@name} value={@value} type={@type} placeholder={@placeholder} class="sg-input" />
    </label>
    """
  end

  @doc "Renders a labeled native select with the Sigra caret."
  attr :label, :string, required: true
  attr :name, :string, required: true
  attr :value, :string, default: ""
  attr :options, :list, required: true

  attr :disabled, :boolean, default: false

  def filter_select(assigns) do
    ~H"""
    <label class="sg-field">
      <span class="sg-field-label">{@label}</span>
      <.native_select name={@name} value={@value} options={@options} disabled={@disabled} />
    </label>
    """
  end

  @doc "Renders a native select with an inset caret. Associate an external label using the ID."
  attr :id, :string, default: nil
  attr :name, :string, required: true
  attr :value, :string, default: ""
  attr :options, :list, required: true

  attr :disabled, :boolean, default: false

  def native_select(assigns) do
    ~H"""
    <span class="sg-select-field">
      <select id={@id} name={@name} class="sg-select" disabled={@disabled}>
        {Phoenix.HTML.Form.options_for_select(@options, @value)}
      </select>
      <svg
        class="sg-select-field__caret"
        width="16"
        height="16"
        viewBox="0 0 16 16"
        aria-hidden="true"
      >
        <path d="m4 6 4 4 4-4" fill="none" stroke="currentColor" stroke-width="1.5" />
      </svg>
    </span>
    """
  end

  @doc "Renders a boolean admin filter using a native checkbox."
  attr :label, :string, required: true
  attr :name, :string, required: true
  attr :checked, :boolean, default: false

  def filter_checkbox(assigns) do
    ~H"""
    <label class="sg-filter-chip">
      <input type="checkbox" name={@name} value="true" checked={@checked} />
      <span>{@label}</span>
    </label>
    """
  end

  @doc "Renders the primary submit button for an admin filter form."
  attr :disabled, :boolean, default: false
  slot :inner_block, required: true

  def filter_submit(assigns) do
    ~H"""
    <button type="submit" class="sg-btn sg-btn--primary" disabled={@disabled}>{render_slot(@inner_block)}</button>
    """
  end

  # ---------------------------------------------------------------------------
  # empty_state/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a centred zero-rows placeholder with a variable body block.

  The `title` attr provides the primary heading. The `inner_block` slot accepts the
  variable body (e.g., filter-specific messaging or a CTA).

  ## Examples

      <.empty_state title="No users match this view">
        <p class="sg-muted sg-text-sm">Try adjusting your filters.</p>
      </.empty_state>
  """
  attr :title, :string, required: true, doc: "the primary heading shown in the empty state"
  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  slot :inner_block, doc: "the variable body rendered below the title (e.g., CTA or filter copy)"

  def empty_state(assigns) do
    ~H"""
    <div class={["sg-empty-state sg-stack sg-stack--3", @class]} {@rest}>
      <p class="sg-empty-state__title">{@title}</p>
      {render_slot(@inner_block)}
    </div>
    """
  end

  # ---------------------------------------------------------------------------
  # page_back/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a single-step back-to-list ghost button with a fixed `&larr;` glyph prefix.

  The label (e.g., "Back to users") is supplied by the caller. The arrow glyph is
  always rendered `aria-hidden` so screen readers read only the label text.

  ## Examples

      <.page_back return_to={~p"/admin/users"} label="Back to users" />
  """
  attr :return_to, :string, required: true, doc: "the URL the button navigates back to"
  attr :label, :string, required: true, doc: "the visible button label (e.g., \"Back to users\")"
  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  def page_back(assigns) do
    ~H"""
    <a class={["sg-btn sg-btn--ghost sg-btn--sm", @class]} href={@return_to} {@rest}>
      <span aria-hidden="true">&larr;</span> {@label}
    </a>
    """
  end

  # ---------------------------------------------------------------------------
  # scope_ribbon/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a persistent in-body scope indicator as a decorative inline span.

  The copy is caller-supplied (e.g., the result of `scope_copy/1`). The component
  emits the stable hook class `sg-scope-ribbon` (consumed by Playwright, per D-07)
  alongside the visual utility classes `sg-muted sg-text-sm`.

  ## Examples

      <.scope_ribbon copy={scope_copy(@admin_scope)} />
  """
  attr :copy, :string, required: true, doc: "the scope indicator copy (e.g., \"Platform admin\")"
  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  def scope_ribbon(assigns) do
    ~H"""
    <span class={["sg-scope-ribbon sg-muted sg-text-sm", @class]} {@rest}>{@copy}</span>
    """
  end

  # ---------------------------------------------------------------------------
  # notice/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a block-level toned contextual alert.

  Ships the final `sg-notice` form per the design contract (D-07). The `data-tone` attribute
  drives visual treatment via CSS. No live-region role is applied by default (D-08):
  Load-present content makes any live-region role inert (WAI-ARIA APG), and adding one
  risks duplicate announcements on LiveView re-render. A live-region role is opt-in
  per call site via `:rest` for genuinely post-load dynamic notices.

  See the [Admin Design Contract](guides/reference/admin-design-contract.md) for the
  full rationale (D-07/D-08/D-09).

  ## Examples

      <.notice tone={:warn}>
        Password reset email could not be delivered.
      </.notice>

      <.notice tone={:ok}>
        Email address verified successfully.
      </.notice>
  """
  attr :tone, :atom,
    values: [:ok, :warn, :risk, :info, nil],
    default: nil,
    doc: "the visual tone applied via data-tone; renders as a string in the HTML attribute"

  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"

  attr :rest, :global,
    doc: "arbitrary HTML attributes (e.g., a live-region role for opt-in post-load notices)"

  slot :inner_block, required: true, doc: "the notice message content"

  def notice(assigns) do
    ~H"""
    <div class={["sg-notice", @class]} data-tone={@tone} {@rest}>
      <div class="sg-text-sm">{render_slot(@inner_block)}</div>
    </div>
    """
  end

  # ---------------------------------------------------------------------------
  # notice_link/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders an inline navigation action for use inside `notice/1` copy.

  This remains a native link and keeps notice content sentence-shaped. Use it
  when the notice names a concrete next step; use `task_card/1` or `sg-btn`
  variants for standalone primary actions.

  ## Examples

      <.notice tone={:risk}>
        3 users need review —
        <.notice_link href="/admin/users?needs_review=true">Review users</.notice_link>
      </.notice>
  """
  attr :href, :string, required: true, doc: "the URL the notice action navigates to"
  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root link"

  slot :inner_block, required: true, doc: "the notice action label"

  def notice_link(assigns) do
    ~H"""
    <a href={@href} class={["sg-notice__action", @class]} {@rest}>
      {render_slot(@inner_block)}
    </a>
    """
  end

  # ---------------------------------------------------------------------------
  # field_help/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a compact label-adjacent help trigger with a non-interactive tooltip.

  Use this for admin form fields whose effect is not obvious from the label alone.
  Keep the tooltip copy brief and plain-language; the panel should not contain
  links or other interactive content.

  ## Examples

      <span class="sg-field-label-row">
        <label class="sg-field-label" for="branding-logo-url">Logo URL</label>
        <.field_help id="branding-logo-url-help" label="Logo URL">
          Shown on generated auth screens and email headers when set.
        </.field_help>
      </span>
  """
  attr :id, :string, required: true, doc: "stable id for the tooltip panel"
  attr :label, :string, required: true, doc: "field label used in the trigger's accessible name"

  attr :open, :boolean,
    default: false,
    doc: "renders the tooltip open for deterministic design-gallery evidence"

  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  slot :inner_block, required: true, doc: "plain explanatory tooltip copy"

  def field_help(assigns) do
    ~H"""
    <span
      class={["sg-field-help", @class]}
      data-sg-field-help-root="true"
      data-help-open={if @open, do: "true", else: nil}
      {@rest}
    >
      <button
        type="button"
        class="sg-field-help__trigger"
        aria-label={"Help: #{@label}"}
        aria-controls={@id}
        aria-describedby={@id}
        aria-expanded={to_string(@open)}
        data-sg-field-help-trigger="true"
      >
        <svg
          class="sg-field-help__icon"
          viewBox="0 0 24 24"
          fill="none"
          focusable="false"
          aria-hidden="true"
        >
          <path
            d="M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z"
            stroke="currentColor"
            stroke-width="1.8"
            stroke-linecap="round"
            stroke-linejoin="round"
          />
          <path
            d="M12 11.25v5"
            stroke="currentColor"
            stroke-width="1.8"
            stroke-linecap="round"
            stroke-linejoin="round"
          />
          <path
            d="M12 7.75h.01"
            stroke="currentColor"
            stroke-width="2.3"
            stroke-linecap="round"
          />
        </svg>
      </button>
      <span id={@id} class="sg-field-help__panel" role="tooltip" hidden={!@open}>
        {render_slot(@inner_block)}
      </span>
    </span>
    """
  end

  # ---------------------------------------------------------------------------
  # skeleton/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a loading-shape placeholder.

  Shimmer motion is owned entirely by the CSS layer (`app.css`) and is stripped by
  the universal `prefers-reduced-motion` rule. No inline motion or transition style
  is added by this component.

  ## Examples

      <.skeleton class="h-8 w-32" />
  """
  attr :class, :any,
    default: nil,
    doc: "additional CSS classes merged onto the root element (e.g., height/width)"

  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  def skeleton(assigns) do
    ~H"""
    <div class={["sg-skeleton", @class]} {@rest}></div>
    """
  end

  # ---------------------------------------------------------------------------
  # timestamp/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders one admin datetime through the single timestamp contract.

  The server always renders the UTC value and derives three strings from one
  input so they cannot drift:

    * `data-utc` and `data-copy` — the full-precision ISO-8601 UTC string
      (`YYYY-MM-DDTHH:MM:SSZ`)
    * `<time datetime>` — the same ISO-8601 string
    * the display text — `YYYY-MM-DD HH:MM:SS` (24-hour, second precision)

  No zone is printed inline; the shell-level preference control states the zone,
  hover carries the complementary rendering, and copy carries the ISO string.
  `nil` renders a muted em dash with no copy affordance and no `data-utc`.
  A `%DateTime{}` is shifted to UTC; a `%NaiveDateTime{}` is treated as UTC. Any
  other non-nil value raises `ArgumentError` rather than rendering a
  populated-but-wrong value (T-158-01).

  Date-only values (`%Date{}`) are not timestamps and must not use this
  component — see the Users-index registered date and invitation expiry.

  ## Examples

      <.timestamp value={@row.inserted_at} class="sg-text-sm" />

  """
  attr :value, :any, required: true, doc: "a %DateTime{}, %NaiveDateTime{}, or nil"
  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"

  def timestamp(assigns) do
    iso = iso(assigns.value)
    assigns = assign(assigns, :iso, iso)

    assigns =
      if iso do
        assign(assigns, :utc_render, utc_render(assigns.value))
      else
        assigns
      end

    ~H"""
    <button
      :if={@iso}
      type="button"
      class={["sg-timestamp", @class]}
      data-copy={@iso}
      data-utc={@iso}
      aria-describedby="sg-timestamp-copy-hint"
    >
      <time datetime={@iso}>{@utc_render}</time>
    </button>
    <span :if={!@iso} class={["sg-muted", @class]}>—</span>
    """
  end

  # ---------------------------------------------------------------------------
  # audit_row/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders an audit event row with an actor summary, optional detail lines, and a
  formatted timestamp. Explorer rows use the standard card-like list treatment;
  the `flat` variant is for compact previews and shows the action once as text.

  This is the single shared component for all three audit surfaces:
  - `AuditIndexLive` mobile card list (`show_detail: true`, `show_codes: true`)
  - `AuditUserLive` mobile card list (`show_detail: true`, `show_codes: true`)
  - `UserShowLive` "Recent audit" preview (`flat: true`)

  Tone is derived from `row.outcome` and `row.action_badge` via the single internal
  `audit_tone/1` helper, which is the authoritative source replacing the divergent
  `row_tone/1` helpers previously present in `AuditIndexLive` and `AuditUserLive`.

  The `format_date/1` helper handles `%DateTime{}` and `%NaiveDateTime{}` values,
  renders `nil` as `"—"`, and raises `ArgumentError` on any other type (D-09 fix).

  ## Examples

      <.audit_row row={row} />

      <.audit_row row={row} show_detail show_codes />

      <.audit_row row={row} flat />

  """
  attr :row, :map, required: true, doc: "the presenter row map for the audit event"

  attr :show_detail, :boolean,
    default: false,
    doc:
      "renders the Actor and Effective user detail lines (on in explorers, off in compact block)"

  attr :show_codes, :boolean,
    default: false,
    doc: "renders the event id and action code lines (on in explorers, off in compact block)"

  attr :flat, :boolean,
    default: false,
    doc: "renders a compact preview row without the card surface or secondary action badge"

  attr :class, :any, default: nil, doc: "additional CSS classes merged onto the root element"
  attr :rest, :global, doc: "arbitrary HTML attributes added to the root element"

  def audit_row(assigns) do
    ~H"""
    <article
      class={[
        "sg-list-row sg-stack sg-stack--2",
        @flat && "sg-audit-row--flat",
        @class
      ]}
      data-tone={if @flat, do: nil, else: audit_tone(@row)}
      {@rest}
    >
      <div class={if @flat, do: "sg-cluster sg-cluster--between sg-audit-row__heading", else: "sg-cluster sg-cluster--2"}>
        <strong :if={@flat} class="sg-audit-row__action">{@row.action_label}</strong>
        <span :if={!@flat} class="sg-status-pill" data-tone={audit_tone(@row)}>{@row.action_label}</span>
        <span :if={not is_nil(@row.action_badge) and not @flat} class="sg-status-pill" data-tone="info">{@row.action_badge}</span>
        <time :if={@flat} class="sg-muted sg-text-xs sg-nowrap">{format_date(@row.inserted_at)}</time>
      </div>
      <span class="sg-muted sg-text-sm">{@row.actor_summary}</span>
      <span :if={@show_detail} class="sg-muted sg-text-sm">Actor: {@row.actor_label}</span>
      <span :if={@show_detail and not is_nil(@row.action_badge)} class="sg-muted sg-text-sm">Effective user: {@row.effective_user_label}</span>
      <time :if={!@flat} class="sg-muted sg-text-xs sg-nowrap">{format_date(@row.inserted_at)}</time>
      <code :if={@show_codes} class="sg-code">{@row.id}</code>
      <code :if={@show_codes} class="sg-code">{@row.action}</code>
    </article>
    """
  end

  # ---------------------------------------------------------------------------
  # audit_table_row/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders the desktop audit table row (`<tr>`) for the shared 4-column audit table.

  This is the single shared component for byte-coherent desktop-table markup across
  both audit pages:
  - `AuditIndexLive` desktop table body
  - `AuditUserLive` desktop table body

  Column order is FROZEN (td:nth-child positional selectors depend on this):
  1. Occurred — timestamp only
  2. Event — `action_label` pill + optional `action_badge` pill + `<details>` disclosure
     holding both raw codes (`event_id` and action code) as `code.sg-code` text nodes
  3. Actor — `actor_summary` span (first) + conditional detail lines
  4. Outcome — risk pill or muted span

  Both raw `code.sg-code` nodes live inside the Event `<td>` disclosure so the
  `firstTexts(desktop, 'code.sg-code', 2)` content-equivalence assertion still returns
  exactly 2 (D-06 contract preserved).

  Tone is derived via the shared private `audit_tone/1` (single source of truth, D-08).
  The Occurred cell renders through `timestamp/1`, the single admin datetime helper,
  so the display text, `<time datetime>`, and copy payload derive from one input.

  ## Examples

      <.audit_table_row row={row} />

      <.audit_table_row :for={row <- @rows} row={row} />

  """
  attr :row, :map, required: true, doc: "the presenter row map for the audit event"

  def audit_table_row(assigns) do
    ~H"""
    <tr data-tone={audit_tone(@row)}>
      <td class="sg-nowrap">
        <div class="sg-stack sg-stack--1">
          <.timestamp value={@row.inserted_at} class="sg-text-sm" />
        </div>
      </td>
      <td>
        <div class="sg-stack sg-stack--1">
          <div class="sg-cluster sg-cluster--2">
            <span class="sg-status-pill" data-tone={audit_tone(@row)}>{@row.action_label}</span>
            <span :if={@row.action_badge} class="sg-status-pill" data-tone="info">{@row.action_badge}</span>
          </div>
          <details>
            <summary class="sg-text-sm sg-muted">Event codes</summary>
            <div class="sg-stack sg-stack--1">
              <code class="sg-code">{@row.id}</code>
              <code class="sg-code">{@row.action}</code>
            </div>
          </details>
        </div>
      </td>
      <td>
        <div class="sg-stack sg-stack--1 sg-text-sm">
          <span>{@row.actor_summary}</span>
          <span :if={@row.action_badge} class="sg-muted">Actor: {@row.actor_label}</span>
          <span :if={@row.action_badge} class="sg-muted">Effective user: {@row.effective_user_label}</span>
        </div>
      </td>
      <td class="sg-show-desktop sg-text-sm">
        <span :if={audit_tone(@row) == "risk"} class="sg-status-pill" data-tone="risk">{@row.outcome}</span>
        <span :if={audit_tone(@row) != "risk"} class="sg-muted">{@row.outcome}</span>
      </td>
    </tr>
    """
  end

  # ---------------------------------------------------------------------------
  # audit_pagination_nav/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders the honest-cursor pagination `<nav>` for both audit pages.

  The nav is rendered only when `multi_page?/1` is true (i.e., at least one of
  `meta.previous_page` or `meta.next_page` is non-nil). When results fit a single
  page the nav is absent entirely — honest cursor pagination (D-10).

  The per-page href divergence (index `page_path/3` vs per-user `page_path/4` with
  `user_id`/`return_to`) is kept in each LiveView; the caller pre-builds the hrefs
  and passes them in (D-09 legitimate divergence stays per-page).

  ## Examples

      <.audit_pagination_nav
        meta={@meta}
        prev_href={page_path(@admin_scope, @current_params, @meta && @meta.previous_page)}
        next_href={page_path(@admin_scope, @current_params, @meta && @meta.next_page)}
      />

  """
  attr :meta, :map, required: true, doc: "cursor pagination meta map from the audit explorer"

  attr :prev_href, :string,
    required: true,
    doc: "href for the Previous page link, pre-built by the caller"

  attr :next_href, :string,
    required: true,
    doc: "href for the Next page link, pre-built by the caller"

  def audit_pagination_nav(assigns) do
    ~H"""
    <nav :if={@meta && multi_page?(@meta)} class="sg-cluster sg-cluster--between">
      <span
        :if={is_nil(@meta.previous_page)}
        class="sg-btn sg-btn--secondary sg-btn--icon is-disabled"
        aria-disabled="true"
      >
        <span aria-hidden="true">&larr;</span>
        <span class="sr-only">Previous page</span>
      </span>
      <a
        :if={@meta.previous_page}
        class="sg-btn sg-btn--secondary sg-btn--icon"
        href={@prev_href}
        aria-label="Previous page"
      >
        <span aria-hidden="true">&larr;</span>
        <span class="sr-only">Previous page</span>
      </a>
      <span class="sg-muted sg-text-sm">Page {@meta.current_page || 1}</span>
      <span
        :if={is_nil(@meta.next_page)}
        class="sg-btn sg-btn--secondary sg-btn--icon is-disabled"
        aria-disabled="true"
      >
        <span aria-hidden="true">&rarr;</span>
        <span class="sr-only">Next page</span>
      </span>
      <a
        :if={@meta.next_page}
        class="sg-btn sg-btn--secondary sg-btn--icon"
        href={@next_href}
        aria-label="Next page"
      >
        <span aria-hidden="true">&rarr;</span>
        <span class="sr-only">Next page</span>
      </a>
    </nav>
    """
  end

  # ---------------------------------------------------------------------------
  # audit_empty_state/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders the audit zero-state, parametrized for per-page copy.

  Wraps the generic `empty_state/1` with audit-specific attributes. The `title` attr
  supplies the heading; the inner block renders the per-page body copy (e.g., the
  filter-aware copy with "Clear all filters" link on the index page, vs the simple
  "no scoped events" copy on the per-user page).

  ## Examples

      <.audit_empty_state title="No audit events match this view">
        <p class="sg-muted sg-text-sm">No audit events match the active filters.</p>
        <div class="sg-cluster sg-cluster--center">
          <a href={index_path(@admin_scope)} class="sg-btn sg-btn--secondary sg-btn--sm">Clear all filters</a>
        </div>
      </.audit_empty_state>

      <.audit_empty_state title="No audit events for this user">
        <p class="sg-muted sg-text-sm">No scoped events are currently tied to this user.</p>
      </.audit_empty_state>

  """
  attr :title, :string, required: true, doc: "the heading for the audit empty state"

  slot :inner_block, doc: "per-page body copy rendered below the title"

  def audit_empty_state(assigns) do
    ~H"""
    <.empty_state title={@title}>
      {render_slot(@inner_block)}
    </.empty_state>
    """
  end

  # ---------------------------------------------------------------------------
  # detail_input/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a single text input field for the auth branding Details panel.

  The `id` and `help_id` are derived deterministically from `name` using the
  `branding-<name>` convention (underscores replaced with hyphens) so the label
  `for` and `<.field_help>` `id` always stay in sync.

  ## Examples

      <.detail_input name="product_name" label="Product name" value={@value} required />

      <.detail_input
        name="logo_url"
        label="Logo URL"
        value={@value}
        help="Shown on generated auth screens and email headers when set."
      />
  """
  attr :name, :string,
    required: true,
    doc: "the form field name (used in both the HTML name and id)"

  attr :label, :string, required: true, doc: "the visible label for the field"
  attr :value, :string, required: true, doc: "the current field value"
  attr :required, :boolean, default: false, doc: "marks the input as required"
  attr :help, :string, default: nil, doc: "optional help tooltip copy"

  def detail_input(assigns) do
    assigns =
      assigns
      |> assign(:id, branding_field_id(assigns.name))
      |> assign(:help_id, branding_help_id(assigns.name))

    ~H"""
    <div class="sg-field">
      <span class="sg-field-label-row">
        <label class="sg-field-label" for={@id}>{@label}</label>
        <.field_help :if={@help} id={@help_id} label={@label}>{@help}</.field_help>
      </span>
      <input
        id={@id}
        class="sg-input"
        name={"branding[#{@name}]"}
        value={@value}
        required={@required}
      />
    </div>
    """
  end

  # ---------------------------------------------------------------------------
  # color_field/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a colour picker control for the auth branding Light/Dark palette panels.

  The control pairs a native `<input type="color">` (hidden circle) with a
  sibling span that mirrors the current hex value as readable text. Client-side
  hooks update the span in real-time as the picker changes.

  Uses the `data-sg-auth-branding-color` and `data-sg-auth-branding-color-value`
  attribute hooks so `AuthBrandingPreview` can push live CSS variable updates.

  ## Examples

      <.color_field :for={{name, label} <- @light_color_fields}
        name={name}
        label={label}
        value={field_value(@draft_params, name)}
      />
  """
  attr :name, :string,
    required: true,
    doc: "the form field name; also used as the hook data attribute value"

  attr :label, :string, required: true, doc: "the accessible label for the colour picker"
  attr :value, :string, required: true, doc: "the current hex colour value (e.g., \"#c2410c\")"

  def color_field(assigns) do
    ~H"""
    <label class="sg-field sg-color-field">
      <span class="sg-field-label">{@label}</span>
      <span class="sg-color-field__control">
        <input
          class="sg-color-field__input"
          type="color"
          name={"branding[#{@name}]"}
          value={@value}
          aria-label={@label}
          phx-throttle="120"
          data-sg-auth-branding-color={@name}
        />
        <span
          class="sg-color-field__value sg-muted sg-text-sm sg-tabular"
          data-sg-auth-branding-color-value={@name}
        >
          {@value}
        </span>
      </span>
    </label>
    """
  end

  # ---------------------------------------------------------------------------
  # preview_pair/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders the side-by-side login + email preview rail for a single branding panel
  (Light, Dark, or Details).

  The two preview surfaces are wrapped in `sg-branding-preview-rail` and accept
  `data-sg-auth-branding-preview` attribute hooks that the `AuthBrandingPreview`
  client hook reads to push live CSS variable updates as the palette changes.

  The `active` flag controls which `data-testid` values are emitted so Playwright
  assertions can target the live panel's previews regardless of tab position.

  ## Examples

      <.preview_pair
        profile={@preview_profile}
        theme="light"
        active={@active_panel == :light}
        login_testid="admin-auth-branding-light-login-preview"
        email_testid="admin-auth-branding-light-email-preview"
        email_surface_testid="admin-auth-branding-light-email-preview-surface"
      />
  """
  attr :profile, :any,
    required: true,
    doc: "the %Sigra.Branding.Profile{} used to derive CSS variables and preview content"

  attr :theme, :string,
    required: true,
    doc: "the data-theme attribute value (\"light\" or \"dark\")"

  attr :active, :boolean, required: true, doc: "true when this panel is the currently visible tab"

  attr :login_testid, :string,
    required: true,
    doc: "data-testid for the sign-in preview card (used when not active)"

  attr :email_testid, :string,
    required: true,
    doc: "data-testid for the email preview card (used when not active)"

  attr :email_surface_testid, :string,
    required: true,
    doc: "data-testid for the email preview surface (used when not active)"

  def preview_pair(assigns) do
    # The preview is theme-pinned via data-theme, so the logo resolves server-side
    # here. The live auth screen cannot do this when theme is :system -- see the
    # <picture> emission in the generated auth components.
    assigns =
      assign(
        assigns,
        :preview_logo,
        Sigra.Branding.logo(assigns.profile, preview_theme(assigns.theme))
      )

    ~H"""
    <section class="sg-branding-preview-rail sg-stack sg-stack--4" data-testid={if @active, do: "admin-auth-preview"}>
      <div class="sg-card sg-stack sg-stack--3" data-testid={@login_testid}>
        <h2 class="sg-section-heading">Sign-in preview</h2>
        <div
          class="sigra-auth sigra-auth--preview"
          data-theme={@theme}
          data-sg-auth-branding-preview="login"
          data-sg-auth-branding-preview-theme={@theme}
          style={Sigra.Branding.css_variables(@profile)}
        >
          <section class="sigra-auth__viewport">
            <div class="sigra-auth__panel">
              <div class="sigra-auth__brand">
                <img :if={@preview_logo} src={@preview_logo} alt={@profile.logo_alt} class="sigra-auth__logo" />
                <div :if={!@preview_logo} class="sigra-auth__mark" aria-hidden="true">
                  <span></span><span></span><span></span>
                </div>
                <p class="sigra-auth__product">{@profile.product_name}</p>
              </div>
              <div class="mx-auto max-w-sm">
                <h1>Log in</h1>
                <p>Use a magic link, passkey, password, or enterprise SSO.</p>
                <div class="sigra-auth-preview-form">
                  <label>Email<input type="email" value="alex@example.com" /></label>
                  <button type="button" class="sigra-auth-action sigra-auth-action--primary sigra-auth-action--block">Send magic link</button>
                </div>
              </div>
            </div>
          </section>
        </div>
      </div>

      <div class="sg-card sg-stack sg-stack--3" data-testid={if @active, do: "admin-email-preview", else: @email_testid}>
        <h2 class="sg-section-heading">Email preview</h2>
        <div
          class="sigra-auth-email-preview"
          data-theme={@theme}
          data-sg-auth-branding-preview="email"
          data-sg-auth-branding-preview-theme={@theme}
          data-testid={if @active, do: "admin-email-preview-surface", else: @email_surface_testid}
          style={Sigra.Branding.css_variables(@profile)}
        >
          <div class="sigra-auth-email-preview__message">
            <strong>{@profile.product_name}</strong>
            <p>
              Confirm your email address by clicking the button below.
            </p>
            <span class="sigra-auth-email-preview__button">
              Confirm email
            </span>
          </div>
        </div>
      </div>
    </section>
    """
  end

  # ---------------------------------------------------------------------------
  # Private helpers for audit_row/1, audit_table_row/1, audit_pagination_nav/1
  # ---------------------------------------------------------------------------

  # Coerces the preview's string data-theme into the atom Sigra.Branding.logo/2 takes.
  defp preview_theme("dark"), do: :dark
  defp preview_theme(_), do: :light

  # Deterministic id for a branding form field ("branding-<name>" with "_" → "-").
  # Used by detail_input/1 to keep the <label for> and input id in sync.
  defp branding_field_id(name), do: "branding-" <> String.replace(name, "_", "-")

  # Help-tooltip id derived from the field id ("branding-<name>-help").
  # Used by detail_input/1 to wire <.field_help id> consistently.
  defp branding_help_id(name), do: branding_field_id(name) <> "-help"

  # Single source of truth for audit tone derivation (D-10).
  # Retires the divergent row_tone/1 (×2) in AuditIndexLive/AuditUserLive and
  # the old audit_tone/1 in UserShowLive.
  defp audit_tone(%{outcome: outcome}) when outcome not in ["success", nil, ""], do: "risk"
  defp audit_tone(%{action_badge: badge}) when not is_nil(badge), do: "info"
  defp audit_tone(_row), do: nil

  # Honest-cursor pagination guard: returns true iff at least one of
  # previous_page/next_page is non-nil. Cursor pagination has no total_pages key.
  # Matches the byte-identical private guards in AuditIndexLive/AuditUserLive (D-10).
  defp multi_page?(nil), do: false

  defp multi_page?(meta) do
    not is_nil(meta.previous_page) or not is_nil(meta.next_page)
  end

  # Single producer of the timestamp ISO-8601 string (UTC, second precision,
  # explicit Z). `data-utc`, `data-copy`, and `<time datetime>` all read this one
  # value, so they cannot drift. nil stays nil; a wrong-typed non-nil value
  # raises rather than rendering a populated-but-wrong value (T-158-01).
  defp iso(nil), do: nil

  defp iso(%DateTime{} = dt) do
    dt
    |> DateTime.shift_zone!("Etc/UTC")
    |> Calendar.strftime("%Y-%m-%dT%H:%M:%SZ")
  end

  defp iso(%NaiveDateTime{} = ndt), do: Calendar.strftime(ndt, "%Y-%m-%dT%H:%M:%SZ")

  defp iso(value) do
    raise ArgumentError,
          "timestamp/1 expected %DateTime{}, %NaiveDateTime{}, or nil, got: #{inspect(value)}"
  end

  # Display text in the one admin format: 24-hour, second precision, no zone.
  defp utc_render(%DateTime{} = dt) do
    dt
    |> DateTime.shift_zone!("Etc/UTC")
    |> Calendar.strftime("%Y-%m-%d %H:%M:%S")
  end

  defp utc_render(%NaiveDateTime{} = ndt), do: Calendar.strftime(ndt, "%Y-%m-%d %H:%M:%S")

  # Date formatting helper for audit timestamps (D-09 fix).
  # Handles %DateTime{} and %NaiveDateTime{} (formats as "%Y-%m-%d %H:%M", no seconds).
  # nil → "—" (explicit nil placeholder).
  # Any other value raises ArgumentError — the catch-all must NOT silently render
  # a populated-but-wrong-typed value into user-facing HEEx (T-158-01 mitigation).
  defp format_date(%DateTime{} = dt), do: Calendar.strftime(dt, "%Y-%m-%d %H:%M")
  defp format_date(%NaiveDateTime{} = ndt), do: Calendar.strftime(ndt, "%Y-%m-%d %H:%M")
  defp format_date(nil), do: "—"

  defp format_date(value) do
    raise ArgumentError,
          "format_date/1 expected %DateTime{}, %NaiveDateTime{}, or nil, got: #{inspect(value)}"
  end

  # ---------------------------------------------------------------------------
  # Session render helpers — promoted from UserSessionsLive and UserShowLive (D-11)
  # Both LiveViews already import Sigra.Admin.Components, so these are
  # available without any import change.
  # Note: scope_copy/1 is intentionally not promoted here — its return text
  # is context-specific across admin LiveViews (each has distinct copy) and
  # promoting a generic version would conflict with the local defp copies in
  # audit_index_live.ex, audit_user_live.ex, branding_live.ex, and
  # users_index_live.ex which all import this module.
  # ---------------------------------------------------------------------------

  @doc false
  def session_type(%{type: type}), do: to_string(type)

  @doc false
  def activity_value(%DateTime{} = at) do
    at
    |> DateTime.shift_zone!("Etc/UTC")
    |> Calendar.strftime("%Y-%m-%d %-I:%M %p %Z")
  end

  @doc false
  def activity_value(_), do: "Not available"

  @doc false
  # Coarse human-readable recency cue beside the absolute timestamp.
  def relative_activity(%DateTime{} = at) do
    diff = DateTime.diff(DateTime.utc_now(), at, :second)

    cond do
      diff < 60 -> "just now"
      diff < 3600 -> "#{div(diff, 60)}m ago"
      diff < 86_400 -> "#{div(diff, 3600)}h ago"
      true -> "#{div(diff, 86_400)}d ago"
    end
  end

  @doc false
  def relative_activity(_), do: nil

  @doc false
  def pluralize(1, label), do: "1 #{label}"
  def pluralize(count, label), do: "#{count} #{label}s"

  # ---------------------------------------------------------------------------
  # status_mark/1
  # ---------------------------------------------------------------------------

  @doc """
  Renders a user's primary status with its word and brand-book square geometry.

  The visible word remains present in the HTML, so status meaning does not depend
  on color or an SVG glyph.
  """
  attr :status, :atom,
    required: true,
    values: [:active, :unconfirmed, :locked, :deleting, :deleted, :suspended],
    doc: "the primary user status represented by the mark"

  attr :size, :atom,
    default: :list,
    values: [:list, :detail],
    doc: "the context size for list rows or user detail"

  def status_mark(assigns) do
    assigns = assign(assigns, :label, status_label(assigns.status))

    ~H"""
    <span
      class={if(@size == :detail, do: "sg-status-mark sg-status-mark--detail", else: "sg-status-mark")}
      data-status={@status}
    >
      <svg
        class="sg-status-mark__glyph"
        viewBox="0 0 20 20"
        width="20"
        height="20"
        aria-hidden="true"
        focusable="false"
      >
        <%= case @status do %>
          <% :active -> %>
            <rect x="2" y="2" width="16" height="16" rx="1.25" fill="currentColor" />
            <path
              d="m6 10 2.5 2.5L14 7"
              fill="none"
              stroke="var(--sg-color-panel)"
              stroke-width="1.75"
              stroke-linecap="round"
              stroke-linejoin="round"
            />
          <% :unconfirmed -> %>
            <rect
              x="2.75"
              y="2.75"
              width="14.5"
              height="14.5"
              fill="none"
              stroke="currentColor"
              stroke-width="1.5"
              stroke-dasharray="2 2"
            />
            <rect x="8" y="8" width="4" height="4" fill="currentColor" />
          <% :locked -> %>
            <rect x="2" y="2" width="16" height="16" rx="1.25" fill="currentColor" />
            <path d="M5 9.25h10v1.5H5z" fill="var(--sg-color-panel)" />
          <% :deleting -> %>
            <rect
              x="2.75"
              y="2.75"
              width="14.5"
              height="14.5"
              fill="none"
              stroke="currentColor"
              stroke-width="1.5"
            />
            <path d="M10 3.5h6.5V10H10z" fill="currentColor" />
          <% :deleted -> %>
            <rect
              x="2.75"
              y="2.75"
              width="14.5"
              height="14.5"
              fill="none"
              stroke="currentColor"
              stroke-width="1.5"
            />
            <path
              d="m6.5 6.5 7 7m0-7-7 7"
              fill="none"
              stroke="currentColor"
              stroke-width="1.5"
              stroke-linecap="round"
            />
          <% :suspended -> %>
            <rect
              x="2.75"
              y="2.75"
              width="14.5"
              height="14.5"
              fill="none"
              stroke="currentColor"
              stroke-width="1.5"
            />
            <path d="M5 7.25h10v1.5H5zM5 11.25h10v1.5H5z" fill="currentColor" />
        <% end %>
      </svg>
      {@label}
    </span>
    """
  end

  @doc false
  def status_for_user(user, opts \\ [])

  def status_for_user(user, opts) when is_map(user) do
    lockout_user = Map.put_new(user, :failed_login_attempts, 0)

    cond do
      scheduled_deletion?(user) -> :deleting
      finalized_deletion?(user) -> :deleted
      Sigra.Lockout.locked?(lockout_user, opts) -> :locked
      is_nil(Map.get(user, :confirmed_at)) -> :unconfirmed
      true -> :active
    end
  end

  defp scheduled_deletion?(user) do
    not is_nil(Map.get(user, :deleted_at)) and
      not is_nil(Map.get(user, :scheduled_deletion_at))
  end

  defp finalized_deletion?(user) do
    not is_nil(Map.get(user, :deleted_at)) and
      is_nil(Map.get(user, :scheduled_deletion_at))
  end

  defp status_label(:active), do: "Active"
  defp status_label(:unconfirmed), do: "Unconfirmed"
  defp status_label(:locked), do: "Locked"
  defp status_label(:deleting), do: "Deletion scheduled"
  defp status_label(:deleted), do: "Deleted"
  defp status_label(:suspended), do: "Suspended"
end

defmodule Sigra.Admin.GlossaryTest do
  use ExUnit.Case, async: true
  @moduledoc false

  import Phoenix.LiveViewTest

  alias Sigra.Admin.Components
  alias Sigra.Test.Brand.CopyScan

  # ---------------------------------------------------------------------------
  # Admin Glossary Drift Guard (D-07)
  #
  # Scans the in-scope admin source files for banned synonym terms. A violation
  # reads: file: <segment> — found '<match>' — use '<canonical>' instead (<description>)
  #
  # The segment replaces the line number because one copy segment may span
  # several lines (a hard-wrapped sentence, a heredoc body), so a line is not the
  # unit the extractor works in.
  #
  # Copy extraction belongs to `CopyScan.copy_segments/3` — the same extractor
  # the brand copy contract runs in CI. It owns the copy extraction rules (string
  # literals, HEEx text nodes, copy attributes), the auth-replica carve-out and
  # heredoc handling. A hand-rolled line scanner cannot do this job: on
  # `lib/sigra/admin/scope_switcher.ex` it produces 13 false positives on HEEx
  # expressions (`org={@org}`, `@org.name`, `:if={@org}`), and its `^\s*defp\s`
  # strip pattern hides `defp scope_label(...), do: "Org · " <> name`.
  #
  # Scope (D-08): the 8 admin LiveViews, components.ex, the compact scope
  # switcher and the audit presenter. Generated auth forms and emails under
  # priv/templates/sigra.install/ are host-owned, never scanned.
  #
  # Carve-outs (@carve_outs) — exactly two, each keyed on one file plus the one
  # trimmed segment it permits, so neither can exempt another file or another
  # string:
  #
  #   * "Org ·" in lib/sigra/admin/scope_switcher.ex — the compact scope pill,
  #     which is width-constrained and so abbreviates. The glossary rules the
  #     pill legitimate in its **Org ·** row; every other visible surface spells
  #     "organization" out.
  #   * "Suspended" in lib/sigra/admin/components.ex — the catalog-only status
  #     specimen ADR 005 Decision 6 mandates. `status_for_user/2` returns only
  #     :deleting, :deleted, :locked, :unconfirmed or :active, so no shipped
  #     surface can render it; the glossary records the same rule on its
  #     `suspend` rows. The specimen is exempted by name, never deleted.
  #
  # The planted-control tests below prove both carve-outs stay narrow: the same
  # word in any other in-scope file is still a violation, and any other banned
  # word in components.ex is still a violation.
  #
  # This test ships with the library so adopters who customize admin copy
  # inherit the drift guard.
  # ---------------------------------------------------------------------------

  @in_scope_files [
    "lib/sigra/admin/live/index_live.ex",
    "lib/sigra/admin/live/organization_live.ex",
    "lib/sigra/admin/live/users_index_live.ex",
    "lib/sigra/admin/live/user_show_live.ex",
    "lib/sigra/admin/live/user_sessions_live.ex",
    "lib/sigra/admin/live/branding_live.ex",
    "lib/sigra/admin/live/audit_index_live.ex",
    "lib/sigra/admin/live/audit_user_live.ex",
    "lib/sigra/admin/components.ex",
    "lib/sigra/admin/scope_switcher.ex",
    "lib/sigra/admin/audit/presenter.ex"
  ]

  @carve_outs %{
    "lib/sigra/admin/scope_switcher.ex" => ["Org ·"],
    "lib/sigra/admin/components.ex" => ["Suspended"]
  }

  describe "admin glossary drift guard" do
    test "no banned synonyms in admin chrome source files" do
      violations =
        @in_scope_files
        |> Enum.flat_map(&check_file/1)

      assert violations == [],
             """
             Banned synonym violations found in admin source files.
             Fix the copy before merging — use the canonical term from guides/reference/admin-glossary.md.

             #{Enum.join(violations, "\n")}
             """
    end
  end

  describe "CopyScan regression — copy extraction" do
    test "an action=\"...\" value is copy, so a banned term inside it is scanned" do
      lines = [~s'<.button action="Review logins">Go</.button>']

      assert CopyScan.copy_segments(:admin, "lib/sigra/admin/x.ex", lines) == ["Review logins"]

      assert violations_for(lines, "lib/sigra/admin/x.ex") != [],
             "an action=\"...\" copy value must still be scanned for banned terms"
    end

    test "the auth-replica carve-out still holds in components.ex" do
      refute "Log in" in segments_of("lib/sigra/admin/components.ex"),
             "the auth-replica preview block is host copy and stays exempt"
    end
  end

  describe "carve-outs are narrow (planted controls)" do
    test "a Suspended segment in another in-scope file is a violation" do
      lines = [~s'~H"""', ~s'<p>Suspended</p>', ~s'"""']

      assert violations_for(lines, "lib/sigra/admin/live/users_index_live.ex") != [],
             "the Suspended carve-out must not exempt another file"
    end

    test "another banned word in components.ex is a violation" do
      lines = [~s'~H"""', ~s'<p>Login</p>', ~s'"""']

      assert violations_for(lines, "lib/sigra/admin/components.ex") != [],
             "the Suspended carve-out must not exempt another string in the same file"
    end

    test "the exact carved-out segments are exempt in their own files" do
      assert violations_for(
               [~s'~H"""', ~s'<p>Suspended</p>', ~s'"""'],
               "lib/sigra/admin/components.ex"
             ) == []

      assert violations_for(
               [~s'~H"""', ~s'<span>Org ·</span>', ~s'"""'],
               "lib/sigra/admin/scope_switcher.ex"
             ) == []
    end

    test "the account ban keeps the glossary's 'account takeover' security idiom" do
      assert violations_for(
               [~s'~H"""', ~s'<p>Account takeover attempt blocked.</p>', ~s'"""'],
               "lib/sigra/admin/live/users_index_live.ex"
             ) == []

      assert violations_for(
               [~s'~H"""', ~s'<p>Account settings</p>', ~s'"""'],
               "lib/sigra/admin/live/users_index_live.ex"
             ) != []
    end
  end

  describe "ADR 005 catalog-only specimen" do
    test ":suspended is still an accepted status_mark/1 value" do
      attr =
        Components.__components__()
        |> Map.fetch!(:status_mark)
        |> Map.fetch!(:attrs)
        |> Enum.find(&(&1.name == :status))

      assert :suspended in attr.opts[:values],
             "ADR 005 Decision 6 keeps a catalog-only Suspended specimen; status_mark/1 must still accept it"
    end

    test "status_mark/1 still renders the Suspended specimen" do
      html = render_component(&Components.status_mark/1, status: :suspended)

      assert html =~ ~s(data-status="suspended")

      visible = html |> String.replace(~r/<[^>]+>/, "") |> String.trim()
      assert visible == "Suspended"
    end
  end

  # ---------------------------------------------------------------------------
  # Core helpers
  # ---------------------------------------------------------------------------

  defp check_file(file_path) do
    file_path
    |> File.read!()
    |> String.split("\n")
    |> violations_for(file_path)
  end

  defp segments_of(file_path) do
    file_path
    |> File.read!()
    |> String.split("\n")
    |> then(&CopyScan.copy_segments(:admin, file_path, &1))
  end

  # Returns a list of violation strings for the copy segments of `lines`.
  # A segment is skipped only when its trimmed value is registered for that same
  # file in @carve_outs.
  defp violations_for(lines, file_path) do
    permitted = Map.get(@carve_outs, file_path, [])

    :admin
    |> CopyScan.copy_segments(file_path, lines)
    |> Enum.reject(&(&1 in permitted))
    |> Enum.flat_map(&segment_violations(file_path, &1))
  end

  defp segment_violations(file_path, segment) do
    for {pattern, canonical, description} <- banned_terms(),
        matched <- matched_texts(pattern, segment) do
      "#{file_path}: #{segment} — found '#{matched}' — use '#{canonical}' instead (#{description})"
    end
  end

  defp matched_texts(pattern, segment) do
    pattern
    |> Regex.compile!([:caseless])
    |> Regex.scan(segment)
    |> Enum.map(fn [matched | _] -> matched end)
  end

  # ---------------------------------------------------------------------------
  # Banned terms
  #
  # Each entry: {regex_pattern, canonical_replacement, description}
  # Patterns use word-boundary anchors (\b) and are matched case-insensitively.
  #
  # "suspended" fires everywhere in the admin lane except the catalog-only
  # `status_label(:suspended)` specimen in components.ex, which @carve_outs
  # exempts by file and exact segment (ADR 005 Decision 6).
  #
  # "account" is banned as a person-noun only. The negative lookahead keeps the
  # glossary's documented security-idiom exception ("account takeover") honest.
  # ---------------------------------------------------------------------------

  defp banned_terms do
    [
      # Auth verb violations — D-02: "sign in" / "sign out" are the canonical verbs
      {"\\blog\\s+in\\b", "sign in", "log in (verb)"},
      {"\\blog\\s+out\\b", "sign out", "log out (verb)"},
      {"\\blogout\\b", "sign out", "logout"},
      {"\\bsignin\\b", "sign in", "signin"},
      {"\\bsign\\s+off\\b", "sign out", "sign off"},
      # Auth noun violations — D-02: "sign-in" is the canonical modifier/noun
      {"\\blogin\\b", "sign-in", "login (noun or modifier)"},
      # Plural sessions — D-02: "sessions" replaces "logins"
      {"\\blogins\\b", "sessions", "logins (plural noun)"},
      # Organization abbreviation in visible copy — D-02: org only in code/slugs
      # \borg\b does NOT match inside "Organization" because \b is a word boundary —
      # "Organization" has no word boundary between "org" and "anization".
      # This pattern catches "org" used standalone in prose copy.
      {"\\borg\\b", "organization", "org (abbreviation — use the full word in visible copy)"},
      # Person-noun violations in org surfaces — D-02: "member(s)" replaces "teammate(s)"
      {"\\bteammates?\\b", "member(s)", "teammate(s)"},
      # Other banned person-noun synonyms (D-02)
      {"\\bcollaborators?\\b", "member(s)", "collaborator(s)"},
      {"\\bseat\\b", "member", "seat (as person-noun)"},
      # No shipped surface may say "Suspended" — the only permitted appearance is
      # the ADR 005 catalog-only specimen, carved out by file and exact segment.
      {"\\bsuspended\\b", "suspend (no shipped surface may say Suspended)",
       "Suspended (no product state)"},
      # "account" as a person-noun; "account takeover" is the allowed security idiom.
      {"\\baccount\\b(?!\\s+takeover)", "user",
       "account (as person-noun; 'account takeover' is the allowed security idiom)"}
    ]
  end
end

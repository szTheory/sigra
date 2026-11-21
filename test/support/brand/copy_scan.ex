defmodule Sigra.Test.Brand.CopyScan do
  @moduledoc """
  Test-only scanner behind `Sigra.Brand.CopyContractTest` (BCOPY-02).

  It reads a scope's files, reduces them to the text a person would read, and
  matches that text against the brand book's wording rules. A match is a *hit*:

      %{scope: "lexicon", kind: "lexicon", file: "README.md", line: "..."}

  `scope` names the scanned surface and `kind` names the rule that matched:

    * `"lexicon"` - a word or phrase from the book's "Do not say" list
      (`brand/brand.json`, `messaging.boilerplate`). Read at call time, never
      retyped, so the pinned book is the single source.
    * `"banned_term"` - a term banned inside one scope.

  Hits carry no line numbers: `line` is the matched text, trimmed and with
  whitespace collapsed (case is kept, matching is case-insensitive). Moving
  code or prose inside a file therefore does not churn the committed baseline.

  ## Baseline

  `test/fixtures/brand/copy-baseline.json` lists the hits that exist today and
  are accepted (the repo's own negations such as "not a hosted service"). It is
  shrink-only: `diff_baseline/2` reports a hit that is not in the baseline as
  new, and a baseline entry with no matching hit as stale. Both fail the test.
  Initialization is opt-in (`SIGRA_BRAND_COPY_BASELINE=init`), writes entries
  only for scopes that are not yet in `initialized_scopes`, and records them
  there. No code path rewrites, shrinks or re-initializes an initialized scope.

  ## Scopes

    * `:lexicon` - `README.md`, `guides/introduction/*.md`, `guides/flows/*.md`.
      Lexicon only, over Markdown prose.
    * `:admin` - every Elixir source under `lib/sigra/admin/` plus the shipped
      admin templates. Raw `lib/sigra/error.ex` stays outside this scope because
      its inventory boundary is limited to `safe_message/1`. The glossary terms,
      the brand book's phrase-level avoid-words and the phrase "admin (operator)"
      are banned, and so is the lexicon.
    * `:generated` - `priv/templates/sigra.install/**` and
      `priv/templates/sigra.gen.oauth/**` (`.ex`, `.eex`, `.heex`). Upgrade
      migrations are outside the lane: they contain migration code, not screens,
      messages or other user-facing copy.
      "log in", "log out", "login", "logout", "signin" and "admin (operator)"
      are banned as *copy*, and so is the lexicon.

  For the two code scopes the text is reduced to *copy segments* before any
  matching: string literals, HEEx text nodes (including the string literals
  inside `{...}` expressions) and user-visible attribute values, including
  `aria-label`, `aria-description`, `title`, `placeholder`, `label`, `alt`,
  `action`, `data-confirm` and `phx-disable-with`. Identifiers, function
  names, route paths (`/users/log_in`, `~p"..."`), atoms (telemetry names such as
  `[:sigra, :auth, :logout, :stop]`), comments, `@doc`/`@moduledoc` text and
  every other attribute are never matched. The admin scope keeps the glossary
  guard's carve-out for the auth-replica preview block, which must be a `<div>`:
  the marker on any other element raises instead of exempting its parent.

  Not scanned: `.js` files (the passkey browser hook ships user-visible status
  messages that no scope reads) and any file outside the scope lists above.

  Source is read with a small purpose-built scanner. Nothing here evaluates repo
  content, and a source it cannot read (an unterminated string, tag or
  expression) raises naming the file instead of being skipped.
  """

  alias Sigra.Test.Brand.RegenGuard

  @root Path.expand("../../..", __DIR__)
  @brand_json "brand/brand.json"
  @baseline_path "test/fixtures/brand/copy-baseline.json"
  @schema_version "sigra.brand-copy-baseline/v1"
  @init_env "SIGRA_BRAND_COPY_BASELINE"
  @init_command "SIGRA_BRAND_COPY_BASELINE=init mix test test/sigra/brand/copy_contract_test.exs"

  @scopes [:lexicon, :admin, :generated]

  @templates_dir "priv/templates/sigra.install"
  @oauth_templates_dir "priv/templates/sigra.gen.oauth"
  @code_exts "{ex,eex,heex}"

  # Attribute values that are visible copy. Every other attribute is markup.
  @copy_attrs ~w(
    aria-label aria-description title placeholder label alt action data-confirm phx-disable-with
  )

  # Known non-text input states render values as controls or data instead of
  # readable text. Missing and invalid type values use HTML's text default.
  @non_readable_input_types ~w(hidden password checkbox radio file image color range date datetime-local month week time number)
  @direct_message_capture ~r/\A(?:(?:[A-Z][A-Za-z0-9_]*|__MODULE__)\.)*(?:put_flash|dgettext)[ \t\r\n]*\(/

  # The admin chrome shows a replica of the host's sign-in screen. Its copy is
  # the host's, so the glossary guard exempts it and so does this scanner.
  @preview_marker "sigra-auth sigra-auth--preview"

  # The glossary guard's terms (test/sigra/admin/glossary_test.exs), adapted.
  # Each entry is `{regex, canonical, description}`.
  @glossary_terms [
    {"\\blog\\s+in\\b", "sign in", "log in (verb)"},
    {"\\blog\\s+out\\b", "sign out", "log out (verb)"},
    {"\\blogout\\b", "sign out", "logout"},
    {"\\bsignin\\b", "sign in", "signin"},
    {"\\bsign\\s+off\\b", "sign out", "sign off"},
    {"\\blogin\\b", "sign-in", "login (noun or modifier)"},
    {"\\blogins\\b", "sessions", "logins (plural noun)"},
    {"\\borg\\b", "organization", "org (abbreviation, use the full word in visible copy)"},
    {"\\bteammates?\\b", "member(s)", "teammate(s)"},
    {"\\bcollaborators?\\b", "member(s)", "collaborator(s)"},
    {"\\bseat\\b", "member", "seat (as person-noun)"}
  ]

  # The generated templates are host-owned auth screens and emails: only the
  # sign-in vocabulary the book retires applies there.
  @generated_terms [
    {"\\blog\\s+in\\b", "sign in", "log in (verb)"},
    {"\\blog\\s+out\\b", "sign out", "log out (verb)"},
    {"\\blogout\\b", "sign out", "logout"},
    {"\\blogin\\b", "sign-in", "login (noun or modifier)"},
    {"\\bsignin\\b", "sign in", "signin"}
  ]

  @operator_term {"\\badmin\\s*\\(operator\\)", "Admin",
                  "admin (operator): the brand book rules plain Admin"}

  # Words from `voice.terms[].avoid` that are ordinary English and would flood
  # the baseline with noise. They are intentionally NOT banned as terms:
  #
  #   delete, cancel   verbs used legitimately on every destructive action
  #   disable          "Disable two-factor" is correct product copy
  #   group, scope     generic nouns ("scope" also names OAuth scopes)
  #   target, subject  "subject" is an email field, "target" an HTML attribute
  #   suspend          canonical in another row of the same table
  #   host, consumer   "host" is a hostname and a technical word in every doc
  #
  # Entries that carry a parenthetical qualifier ("account (as a person)",
  # "remove (for the user)", "WebAuthn (in screens)", "recovery codes
  # (unchecked)") are contextual rules a regex cannot honour, so they are
  # skipped as well.
  @generic_avoid ~w(delete cancel disable group scope target subject suspend host consumer)

  @code_scopes [:admin, :generated]
  @doc_attr ~r/\A(?:moduledoc|doc|typedoc)[ \t]+/
  @eex_installer_tag ~r/<%(?!%).*?%>/s
  @word_separator_entity ~r/&(?:nbsp|#0*160|#x0*a0);/i

  @markdown_globs ["README.md", "guides/introduction/*.md", "guides/flows/*.md"]

  # Markdown lines that stand alone and never join the text around them: ATX
  # headings, table rows, thematic breaks and setext underlines, HTML lines and
  # reference definitions.
  @standalone_line ~r/\A(?:[#]{1,6}(?:\s|\z)|\||<|\[[^\]]+\]:|[-*_=](?:\s*[-*_=]){2,}\z)/
  @list_item ~r/\A(?:[-*+]|\d{1,9}[.)])\s+(.*)\z/
  @quote_marker ~r/\A(?:>\s?)+/

  @fenced_block ~r/^[ \t]*(`{3,}|~{3,})[^\n]*\n.*?^[ \t]*\1[ \t]*$/ms
  @html_comment ~r/<!--.*?-->/s

  @type hit :: %{
          scope: String.t(),
          kind: String.t(),
          file: String.t(),
          line: String.t()
        }
  @type baseline :: %{initialized_scopes: [String.t()], entries: [hit()]}

  @doc "Scopes this scanner implements, in the order they were added."
  @spec scopes() :: [atom()]
  def scopes, do: @scopes

  @doc "Absolute path of the committed baseline."
  @spec baseline_path() :: Path.t()
  def baseline_path, do: Path.join(@root, @baseline_path)

  @doc """
  The book's "Do not say" words and phrases, read from `brand/brand.json`.

  Takes the first sentence of the `messaging.boilerplate` row labelled
  "Do not say" (the rest of the row explains the rule), drops quotation marks
  and splits it into lowercase terms. Raises if the row is missing, so a
  restructured book cannot silently empty the lexicon.
  """
  @spec lexicon_words() :: [String.t()]
  def lexicon_words do
    row =
      @root
      |> Path.join(@brand_json)
      |> File.read!()
      |> JSON.decode!()
      |> get_in(["messaging", "boilerplate"])
      |> Enum.find(&match?(["Do not say" | _], &1))

    case row do
      [_label, text] ->
        [sentence | _] = String.split(text, ~r/\.\s/, parts: 2)

        sentence
        |> String.replace(["“", "”", "\""], "")
        |> String.split(~r/,\s*|\s+or\s+/u, trim: true)
        |> Enum.map(&(&1 |> String.trim() |> String.downcase()))
        |> Enum.reject(&(&1 == ""))

      nil ->
        raise ArgumentError, "#{@brand_json} messaging.boilerplate has no \"Do not say\" row"
    end
  end

  @doc """
  Repo-relative files a scope scans, sorted.

  `:lexicon` is `README.md`, `guides/introduction/*.md` and `guides/flows/*.md`.
  `:admin` is every Elixir source under `lib/sigra/admin/` plus the shipped admin
  templates under `priv/templates/sigra.install/admin/`. Raw `lib/sigra/error.ex`
  remains excluded because the inventory scopes that file to `safe_message/1`,
  and this scanner cannot preserve that AST boundary. `:generated` is every
  `.ex`, `.eex` and `.heex` file under `priv/templates/sigra.install/` and
  `priv/templates/sigra.gen.oauth/`. Upgrade migrations are excluded because
  their generated files are database migration code and contain no user-facing
  screens, messages or other copy.

  CSS, SVG and JSON files carry no copy. JS files do (the passkey browser hook
  ships user-visible status messages) but the scanner does not read them, so
  copy in a `.js` file is outside every scope and is not checked.
  """
  @spec files_for(atom()) :: [String.t()]
  def files_for(:lexicon) do
    @markdown_globs |> Enum.flat_map(&wildcard/1) |> Enum.sort()
  end

  def files_for(:admin) do
    library = wildcard("lib/sigra/admin/**/*.ex")
    templates = wildcard("#{@templates_dir}/admin/**/*.#{@code_exts}")

    Enum.sort(library ++ templates)
  end

  def files_for(:generated) do
    [@templates_dir, @oauth_templates_dir]
    |> Enum.flat_map(&wildcard("#{&1}/**/*.#{@code_exts}"))
    |> Enum.sort()
  end

  @doc """
  The banned terms of a code scope as `{regex, canonical, description}`.

  `:generated` bans the sign-in vocabulary the book retires. `:admin` adds the
  glossary guard's terms, the phrase-level avoid-words from
  `brand/brand.json` `voice.terms[].avoid` (read at call time, minus the
  ordinary-English words listed in the source) and "admin (operator)".
  """
  @spec banned_terms(atom()) :: [{Regex.t(), String.t(), String.t()}]
  def banned_terms(:generated), do: compile_terms(@generated_terms ++ [@operator_term])

  def banned_terms(:admin) do
    compile_terms(@glossary_terms ++ [@operator_term]) ++ avoid_terms()
  end

  @doc """
  Scans in-memory `lines` of `file` under `scope` and returns its hits.

  Does no file I/O. For `:lexicon` the lines are Markdown: fenced code blocks
  and HTML comments are removed first, because the book's words inside a
  command or a comment are not prose. For `:admin` and `:generated` the lines
  are Elixir or HEEx source, reduced to copy segments first (see the module
  doc); a file under `priv/templates/` also has its installer EEx tags
  (`<%= ... %>`) removed. Matching is whole-word and case-insensitive. A copy
  segment or prose line yields at most one hit per kind.

  A phrase that a hard-wrapped source line splits ("Please log" / "in to
  continue") matches no single line, so consecutive lines of one text (a
  Markdown paragraph or list item, a run of HEEx or heredoc text lines) are also
  matched joined by a space. A match that crosses a line break is a hit whose
  text is the lines it spans, so a phrase cannot escape by being wrapped.
  Matches inside one line stay exactly as before. Markup lines are only joined
  when the next line opens with plain text: a line that opens with a tag or an
  expression starts a new node, so a phrase split around an inline tag at a line
  start (`log` then `<b>in</b>`) is not seen.
  """
  @spec scan_lines(atom(), String.t(), [String.t()]) :: [hit()]
  def scan_lines(:lexicon, file, lines) do
    rules = [{"lexicon", lexicon_regexes()}]
    prose = prose_lines(lines)

    line_hits = Enum.flat_map(prose, &line_hits(:lexicon, file, &1, rules))
    flow_hits = prose |> prose_flows() |> Enum.flat_map(&flow_hits(:lexicon, file, &1, rules))

    line_hits ++ flow_hits
  end

  def scan_lines(scope, file, lines) when scope in @code_scopes do
    rules = [
      {"banned_term", for({regex, _canonical, _description} <- banned_terms(scope), do: regex)},
      {"lexicon", lexicon_regexes()}
    ]

    items = segment_items(scope, file, lines)

    segment_hits =
      for segment when is_binary(segment) <- items,
          hit <- line_hits(scope, file, segment, rules),
          do: hit

    flow_hits =
      for {:flow, parts} <- items, hit <- flow_hits(scope, file, parts, rules), do: hit

    segment_hits ++ flow_hits
  end

  @doc """
  The copy segments of in-memory `lines` of `file` for a code scope (`:admin` or
  `:generated`): exactly the text `scan_lines/3` matches against, trimmed and
  whitespace-collapsed, in source order. Does no file I/O.

  Raises `ArgumentError` naming `file` when the source has an unterminated
  string, heredoc, tag or expression.
  """
  @spec copy_segments(atom(), String.t(), [String.t()]) :: [String.t()]
  def copy_segments(scope, file, lines) when scope in @code_scopes do
    for segment when is_binary(segment) <- segment_items(scope, file, lines), do: segment
  end

  # The segments of `copy_segments/3` in source order, each `{:flow, parts}` item
  # following the segments it joins: consecutive lines of one hard-wrapped text.
  defp segment_items(scope, file, lines) do
    ctx = %{
      carve_out: scope == :admin,
      installer_tags: String.starts_with?(file, "priv/templates/")
    }

    lines |> Enum.join("\n") |> segments(file, ctx)
  end

  @doc "Scans every real file of `scope` and returns its hits, sorted and with duplicates kept."
  @spec scan(atom()) :: [hit()]
  def scan(scope) when scope in @scopes do
    scope
    |> files_for()
    |> Enum.flat_map(fn file ->
      lines = @root |> Path.join(file) |> File.read!() |> String.split("\n")
      scan_lines(scope, file, lines)
    end)
    |> Enum.sort_by(&hit_key/1)
  end

  @doc """
  Normalizes matched text for the baseline: trimmed, every run of whitespace
  collapsed to one space. No line number is ever part of it.
  """
  @spec normalize(String.t()) :: String.t()
  def normalize(text) do
    text
    |> String.replace(@word_separator_entity, " ")
    |> String.replace(~r/\s+/u, " ")
    |> String.trim()
  end

  @doc """
  Reads the committed baseline. A missing file is an empty, uninitialized
  baseline. A different `schema_version` raises.
  """
  @spec load_baseline() :: baseline()
  def load_baseline do
    path = baseline_path()

    if File.regular?(path) do
      data = path |> File.read!() |> JSON.decode!()

      if data["schema_version"] != @schema_version do
        raise ArgumentError,
              "#{@baseline_path}: schema_version #{inspect(data["schema_version"])}, expected #{inspect(@schema_version)}"
      end

      %{
        initialized_scopes: Map.fetch!(data, "initialized_scopes"),
        entries:
          for entry <- Map.fetch!(data, "entries") do
            %{
              scope: entry["scope"],
              kind: entry["kind"],
              file: entry["file"],
              line: entry["line"]
            }
          end
      }
    else
      %{initialized_scopes: [], entries: []}
    end
  end

  @doc """
  Diffs real `hits` against baseline `entries`, counting duplicates.

  Returns `[new: hits_not_in_baseline, stale: entries_without_a_hit]`. A line
  that occurs twice in one file is two hits and needs two entries, so a
  repeated violation cannot hide behind an existing one.
  """
  @spec diff_baseline([hit()], [hit()]) :: [new: [hit()], stale: [hit()]]
  def diff_baseline(hits, entries) do
    hit_counts = Enum.frequencies_by(hits, &hit_key/1)
    entry_counts = Enum.frequencies_by(entries, &hit_key/1)

    [
      new: surplus(hits, hit_counts, entry_counts),
      stale: surplus(entries, entry_counts, hit_counts)
    ]
  end

  @doc """
  Returns the baseline to write after an opt-in initialization.

  For each scope in `scopes` that is not yet in `initialized_scopes`, calls
  `scan_fun` and adds the hits as entries and the name as initialized, even
  when there are zero hits. Entries of an initialized scope are never touched,
  whatever `scan_fun` returns for it.
  """
  @spec init_baseline(baseline(), [atom()], (atom() -> [hit()])) :: baseline()
  def init_baseline(%{initialized_scopes: done, entries: entries}, scopes, scan_fun) do
    pending = for scope <- scopes, Atom.to_string(scope) not in done, do: scope

    %{
      initialized_scopes: done ++ Enum.map(pending, &Atom.to_string/1),
      entries: entries ++ Enum.flat_map(pending, scan_fun)
    }
  end

  @doc """
  True only when the opt-in initialization environment variable is `init`.

  Raises when it is, and the run is a CI run: see `Sigra.Test.Brand.RegenGuard`.
  `env` defaults to the process environment and exists so tests can plant one.
  """
  @spec init_requested?(RegenGuard.env()) :: boolean()
  def init_requested?(env \\ RegenGuard.environment()),
    do: RegenGuard.requested?(@init_env, "init", env)

  @doc "The exact command a maintainer runs to initialize scopes that are not initialized yet."
  @spec init_command() :: String.t()
  def init_command, do: @init_command

  @doc """
  Opt-in baseline initialization against the real files. Writes the baseline
  only when at least one scope is not initialized yet; otherwise it does nothing.
  """
  @spec init_baseline!() :: :ok
  def init_baseline! do
    current = load_baseline()
    next = init_baseline(current, @scopes, &scan/1)

    if next.initialized_scopes != current.initialized_scopes do
      File.mkdir_p!(Path.dirname(baseline_path()))
      File.write!(baseline_path(), render_baseline(next.initialized_scopes, next.entries))
    end

    :ok
  end

  @doc """
  Renders a baseline deterministically: sorted keys, two-space indent, one key
  per line, `initialized_scopes` sorted with one name per line, and each entry
  on ONE line as an inline object with sorted keys, so a line-oriented grep or
  diff counts real entries. The stdlib `JSON` module only emits compact
  single-line JSON, so it is used here for scalar leaves only.
  """
  @spec render_baseline([String.t()], [hit()]) :: String.t()
  def render_baseline(initialized_scopes, entries) do
    entry_lines =
      entries
      |> Enum.sort_by(&hit_key/1)
      |> Enum.map(&("    " <> entry_json(&1)))

    scope_lines =
      initialized_scopes
      |> Enum.sort()
      |> Enum.map(&("    " <> JSON.encode!(&1)))

    [
      "{",
      "  \"entries\": " <> array(entry_lines) <> ",",
      "  \"initialized_scopes\": " <> array(scope_lines) <> ",",
      "  \"schema_version\": " <> JSON.encode!(@schema_version),
      "}"
    ]
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end

  # -- baseline rendering ----------------------------------------------------

  defp array([]), do: "[]"
  defp array(lines), do: "[\n" <> Enum.join(lines, ",\n") <> "\n  ]"

  defp entry_json(entry) do
    fields =
      for key <- [:file, :kind, :line, :scope] do
        JSON.encode!(Atom.to_string(key)) <> ": " <> JSON.encode!(Map.fetch!(entry, key))
      end

    "{" <> Enum.join(fields, ", ") <> "}"
  end

  # -- matching --------------------------------------------------------------

  defp hit_key(hit), do: {hit.scope, hit.file, hit.kind, hit.line}

  # The items of `items` whose key occurs more often than in `other_counts`,
  # once per surplus occurrence.
  defp surplus(items, counts, other_counts) do
    items
    |> Enum.uniq_by(&hit_key/1)
    |> Enum.flat_map(fn item ->
      key = hit_key(item)
      extra = Map.fetch!(counts, key) - Map.get(other_counts, key, 0)
      List.duplicate(item, max(extra, 0))
    end)
    |> Enum.sort_by(&hit_key/1)
  end

  # `rules` is `[{kind, [Regex]}]`. A text yields at most one hit per kind.
  defp line_hits(scope, file, text, rules) do
    for {kind, regexes} <- rules, Enum.any?(regexes, &Regex.match?(&1, text)) do
      %{scope: Atom.to_string(scope), kind: kind, file: file, line: normalize(text)}
    end
  end

  # `parts` are consecutive lines of one text. Matches the rules against them
  # joined by a space and keeps only the matches that cross a line break (a
  # match inside one line is already a hit of that line). Returns one hit per
  # kind and distinct spanned text, the text being the lines the match spans.
  defp flow_hits(scope, file, parts, rules) do
    spans = part_spans(parts)
    joined = Enum.join(parts, " ")

    for {kind, regexes} <- rules,
        text <-
          regexes
          |> Enum.flat_map(&cross_line_texts(&1, joined, parts, spans))
          |> Enum.uniq() do
      %{scope: Atom.to_string(scope), kind: kind, file: file, line: text}
    end
  end

  # The `{start, stop}` byte span of each part inside the parts joined by a space.
  defp part_spans(parts) do
    {spans, _next} =
      Enum.map_reduce(parts, 0, fn part, start ->
        stop = start + byte_size(part)
        {{start, stop}, stop + 1}
      end)

    spans
  end

  defp cross_line_texts(regex, joined, parts, spans) do
    for [{start, length} | _groups] <- Regex.scan(regex, joined, return: :index),
        [first | _] = covered = covered_parts(spans, start, length),
        length(covered) > 1 do
      parts |> Enum.slice(first..List.last(covered)//1) |> Enum.join(" ")
    end
  end

  defp covered_parts(spans, start, length) do
    for {{from, to}, index} <- Enum.with_index(spans), from < start + length and start < to do
      index
    end
  end

  # Whole-word, case-insensitive. A space or hyphen inside a phrase matches
  # either, so "zero trust" also catches "zero-trust".
  defp lexicon_regexes do
    for word <- lexicon_words() do
      body =
        word |> String.split(~r/[\s-]+/u, trim: true) |> Enum.map_join("[\\s-]+", &Regex.escape/1)

      Regex.compile!("\\b" <> body <> "\\b", "iu")
    end
  end

  # -- Markdown --------------------------------------------------------------

  defp prose_lines(lines) do
    lines
    |> Enum.join("\n")
    |> then(&Regex.replace(@fenced_block, &1, "\n"))
    |> then(&Regex.replace(@html_comment, &1, ""))
    |> String.split("\n")
  end

  # Runs of consecutive prose lines that read as one text: a paragraph or a list
  # item with its continuation lines. A blank line, a heading, a table row, a
  # rule, an HTML line or a reference definition ends a run and joins nothing; a
  # list item starts a new one. Only runs of two or more lines are returned, as
  # lists of trimmed text (list and block-quote markers removed).
  defp prose_flows(lines) do
    {flows, current} =
      Enum.reduce(lines, {[], []}, fn line, {flows, current} ->
        case markdown_line(line) do
          :break -> {close_flow(current, flows), []}
          {:item, text} -> {close_flow(current, flows), [normalize(text)]}
          {:text, text} -> {flows, [normalize(text) | current]}
        end
      end)

    flows |> then(&close_flow(current, &1)) |> Enum.reverse()
  end

  defp close_flow([_, _ | _] = current, flows), do: [Enum.reverse(current) | flows]
  defp close_flow(_current, flows), do: flows

  defp markdown_line(line) do
    trimmed = String.trim(line)

    cond do
      trimmed == "" ->
        :break

      Regex.match?(@standalone_line, trimmed) ->
        :break

      item = Regex.run(@list_item, trimmed) ->
        {:item, Enum.at(item, 1)}

      true ->
        {:text, Regex.replace(@quote_marker, trimmed, "")}
    end
  end

  defp wildcard(pattern) do
    @root
    |> Path.join(pattern)
    |> Path.wildcard()
    |> Enum.filter(&File.regular?/1)
    |> Enum.map(&Path.relative_to(&1, @root))
  end

  # -- banned terms ----------------------------------------------------------

  defp compile_terms(terms) do
    for {source, canonical, description} <- terms do
      {Regex.compile!(source, "iu"), canonical, description}
    end
  end

  # Phrase-level and unambiguous avoid-words from the brand book, e.g.
  # "end user", "workspace", "scaffold". Whitespace inside a phrase matches any
  # run of whitespace; a hyphen is literal, so "step-up" does not match
  # "step up".
  defp avoid_terms do
    @root
    |> Path.join(@brand_json)
    |> File.read!()
    |> JSON.decode!()
    |> get_in(["voice", "terms"])
    |> Enum.flat_map(fn %{"term" => term, "avoid" => avoid} ->
      avoid
      |> String.split(",", trim: true)
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == "" or String.contains?(&1, "(") or &1 in @generic_avoid))
      |> Enum.map(&{avoid_regex(&1), term, "brand book avoid-word: #{&1}"})
    end)
  end

  defp avoid_regex(phrase) do
    body = phrase |> String.split(~r/\s+/u, trim: true) |> Enum.map_join("\\s+", &Regex.escape/1)
    Regex.compile!("\\b" <> body <> "\\b", "iu")
  end

  # -- copy segments ---------------------------------------------------------
  #
  # A small scanner, not a parser: it only has to tell copy from everything else.
  # Each function takes the remaining binary and an accumulator of segments
  # (newest first) and returns the accumulator. An unterminated literal, tag or
  # expression raises `ArgumentError` rather than silently dropping the rest.

  defp segments(text, file, ctx) do
    text
    |> strip_installer_tags(ctx)
    |> code(ctx, [])
    |> Enum.reverse()
  rescue
    error in ArgumentError ->
      reraise ArgumentError, "#{file}: #{Exception.message(error)}", __STACKTRACE__
  end

  # Installer templates carry `<%= ... %>` tags that the installer fills in; a
  # runtime EEx tag inside a `~H` body is written `<%%= ... %>` and is kept.
  defp strip_installer_tags(text, %{installer_tags: true}),
    do: Regex.replace(@eex_installer_tag, text, "")

  defp strip_installer_tags(text, _ctx), do: text

  # Elixir source. Comments, atoms, non-copy sigils and documentation contribute
  # nothing; string literals and `~H` bodies are copy.
  defp code(<<>>, _ctx, acc), do: acc

  # A character literal (`?#`, `?"`, `?\\n`) is neither a comment nor a string.
  defp code(<<"?\\", _escaped, rest::binary>>, ctx, acc), do: code(rest, ctx, acc)
  defp code(<<"?", _char::utf8, rest::binary>>, ctx, acc), do: code(rest, ctx, acc)

  defp code(<<"#", rest::binary>>, ctx, acc), do: code(skip_line(rest), ctx, acc)

  # A logical AND expression is not a function capture; consume the pair before
  # checking whether a single `&` precedes a captured message function.
  defp code(<<"&&", rest::binary>>, ctx, acc), do: code(rest, ctx, acc)

  defp code(<<"&", rest::binary>>, ctx, acc) do
    candidate = String.trim_leading(rest)

    case captured_call_arguments(candidate) do
      {:ok, args, tail} ->
        capture_ctx = Map.put(ctx, :suppress_direct_messages, true)
        acc = Enum.reduce(args, acc, &code(&1, capture_ctx, &2))
        code(tail, ctx, acc)

      :error ->
        code(rest, ctx, acc)
    end
  end

  defp code(<<"@", rest::binary>>, ctx, acc) do
    case Regex.run(@doc_attr, rest) do
      [head] -> code(skip_doc_value(drop(rest, head)), ctx, acc)
      nil -> code(rest, ctx, acc)
    end
  end

  # An identifier is consumed whole, so a keyword that merely ends in `doc` (`my_doc:`)
  # is never mistaken for `doc:`. `attr :x, :string, doc: "..."` documents a component
  # for developers, whether its value follows on the same line or the next.
  defp code(<<first, _rest::binary>> = input, ctx, acc)
       when first in ?a..?z or first in ?A..?Z or first == ?_ do
    [identifier] = Regex.run(~r/\A[A-Za-z_][A-Za-z0-9_]*[?!]?/, input)

    case {identifier, drop(input, identifier)} do
      {"doc", <<":", value::binary>>} ->
        code(skip_doc_value(String.trim_leading(value)), ctx, acc)

      {definition, rest}
      when definition in ["def", "defp", "defmacro", "defmacrop", "defguard", "defguardp"] ->
        code(skip_message_function_head(rest), ctx, acc)

      {identifier, rest} ->
        direct_acc =
          if Map.get(ctx, :suppress_direct_messages, false),
            do: acc,
            else: direct_message_segment(identifier, rest, acc)

        code(rest, ctx, direct_acc)
    end
  end

  defp code(<<"~H\"\"\"", rest::binary>>, ctx, acc) do
    {body, rest} = take_heredoc(rest)
    code(rest, ctx, markup(body, :brace, ctx, acc))
  end

  defp code(<<"~H\"", rest::binary>>, ctx, acc) do
    {raw, rest} = take_string(rest)
    code(rest, ctx, markup(raw, :brace, ctx, acc))
  end

  defp code(<<"~H'''", rest::binary>>, ctx, acc) do
    {body, rest} = take_heredoc(rest, "'''")
    code(rest, ctx, markup(body, :brace, ctx, acc))
  end

  # `~H(...)`, `~H[...]`, `~H{...}` and the other delimiters: the body ends at the
  # first unescaped closing delimiter, as in Elixir (delimiters do not nest).
  defp code(<<"~H", delimiter, rest::binary>>, ctx, acc)
       when delimiter in [?(, ?[, ?{, ?<, ?|, ?/, ?'] do
    {body, rest} = take_sigil_body(rest, closing(delimiter))
    code(rest, ctx, markup(body, :brace, ctx, acc))
  end

  # Every other sigil (~p paths, ~r regexes, ~w word lists, ~s) is not copy.
  defp code(<<"~", name, delimiter, rest::binary>>, ctx, acc)
       when (name in ?a..?z or name in ?A..?Z) and
              delimiter in [?", ?', ?/, ?|, ?(, ?[, ?{, ?<] do
    code(skip_sigil(delimiter, rest), ctx, acc)
  end

  # A quoted atom (`:"some name"`) is an identifier.
  defp code(<<":\"", rest::binary>>, ctx, acc) do
    {_raw, rest} = take_string(rest)
    code(rest, ctx, acc)
  end

  defp code(<<"\"\"\"", rest::binary>>, ctx, acc) do
    {body, rest} = take_heredoc(rest)
    code(rest, ctx, markup(body, :interp, ctx, acc))
  end

  defp code(<<"\"", rest::binary>>, ctx, acc) do
    {raw, rest} = take_string(rest)
    {raw, rest} = take_concat_literals(raw, rest)
    code(rest, ctx, literal(raw, ctx, acc))
  end

  defp code(<<_byte, rest::binary>>, ctx, acc), do: code(rest, ctx, acc)

  # A string literal: its text outside `#{...}` is a segment when it reads as
  # copy, and the expressions inside are scanned for further literals.
  defp literal(raw, ctx, acc) do
    {text, expressions} = split_interpolation(raw)
    acc = Enum.reduce(expressions, acc, &code(&1, ctx, &2))
    text = unescape(text)

    if copy_literal?(text), do: [normalize(text) | acc], else: acc
  end

  # A one-word lowercase literal is copy only at a direct user-message
  # position. put_flash/2 covers pipeline calls; put_flash/3 covers ordinary
  # calls with the conn argument. dgettext/2-3 takes its msgid at position two.
  defp direct_message_segment(identifier, rest, acc)
       when identifier in ["put_flash", "dgettext"] do
    with <<?(, arguments::binary>> <- String.trim_leading(rest),
         {:ok, args, _tail} <- take_call_arguments(arguments),
         index when is_integer(index) <- message_argument_index(identifier, length(args)),
         argument when is_binary(argument) <- Enum.at(args, index),
         raw when is_binary(raw) <- direct_string_body(argument),
         text <- raw |> split_interpolation() |> elem(0) |> unescape(),
         false <- copy_literal?(text),
         true <- Regex.match?(~r/\A\p{Ll}+\z/u, text) do
      [normalize(text) | acc]
    else
      _ -> acc
    end
  end

  defp direct_message_segment(_identifier, _rest, acc), do: acc

  defp message_argument_index("put_flash", 2), do: 1
  defp message_argument_index("put_flash", 3), do: 2
  defp message_argument_index("dgettext", arity) when arity in [2, 3], do: 1
  defp message_argument_index(_identifier, _arity), do: nil

  defp skip_message_function_head(rest) do
    candidate = String.trim_leading(rest)

    case Regex.run(~r/\A(?:put_flash|dgettext)[ \t]*\(/, candidate) do
      [head] ->
        case take_call_arguments(drop(candidate, head)) do
          {:ok, _arguments, tail} -> tail
          _other -> rest
        end

      nil ->
        rest
    end
  end

  defp direct_string_body(argument) do
    argument
    |> String.trim()
    |> unwrap_grouped_expression()
    |> direct_static_string_sequence()
  end

  defp unwrap_grouped_expression(<<"(", rest::binary>> = expression) do
    case take_call_arguments(rest) do
      {:ok, [inner], tail} ->
        if String.trim(tail) == "",
          do: unwrap_grouped_expression(String.trim(inner)),
          else: expression

      _other ->
        expression
    end
  end

  defp unwrap_grouped_expression(expression), do: expression

  defp direct_static_string_sequence(expression) do
    case take_static_string_literal(String.trim_leading(expression)) do
      {:ok, raw, rest} -> concat_static_strings(rest, raw)
      :error -> nil
    end
  end

  defp concat_static_strings(rest, raw) do
    case String.trim_leading(rest) do
      <<"<>", after_operator::binary>> ->
        case take_static_string_literal(String.trim_leading(after_operator)) do
          {:ok, next, tail} -> concat_static_strings(tail, raw <> next)
          :error -> nil
        end

      _other ->
        if String.trim(rest) == "", do: raw, else: nil
    end
  end

  defp take_static_string_literal(<<"\"\"\"", rest::binary>>) do
    {raw, rest} = take_heredoc(rest)
    static_string_literal(raw, rest)
  end

  defp take_static_string_literal(<<"\"", rest::binary>>) do
    {raw, rest} = take_string(rest)
    static_string_literal(raw, rest)
  end

  defp take_static_string_literal(<<"~", sigil, "\"\"\"", rest::binary>>)
       when sigil in [?s, ?S] do
    {raw, rest} = take_heredoc(rest)
    static_string_literal(raw, rest)
  end

  defp take_static_string_literal(<<"~", sigil, "'''", rest::binary>>) when sigil in [?s, ?S] do
    {raw, rest} = take_heredoc(rest, "'''")
    static_string_literal(raw, rest)
  end

  defp take_static_string_literal(<<"~", sigil, delimiter, rest::binary>>)
       when sigil in [?s, ?S] and delimiter in [?", ?', ?/, ?|, ?(, ?[, ?{, ?<] do
    {raw, rest} = take_sigil_body(rest, closing(delimiter))
    static_string_literal(raw, rest)
  end

  defp take_static_string_literal(_expression), do: :error

  defp static_string_literal(raw, rest) do
    case split_interpolation(raw) do
      {_text, []} -> {:ok, raw, rest}
      {_text, _expressions} -> :error
    end
  end

  defp captured_call_arguments(<<"(", rest::binary>>), do: take_call_arguments(rest)

  defp captured_call_arguments(candidate) do
    case Regex.run(@direct_message_capture, candidate) do
      [head] -> take_call_arguments(drop(candidate, head))
      nil -> :error
    end
  end

  defp take_call_arguments(rest), do: take_call_arguments(rest, [], [], [])

  defp take_call_arguments(<<")", rest::binary>>, [], current, args) do
    {:ok, Enum.reverse([IO.iodata_to_binary(current) | args]), rest}
  end

  defp take_call_arguments(<<"#", rest::binary>>, stack, current, args) do
    take_call_arguments(skip_line(rest), stack, current, args)
  end

  defp take_call_arguments(<<",", rest::binary>>, [], current, args) do
    take_call_arguments(rest, [], [], [IO.iodata_to_binary(current) | args])
  end

  defp take_call_arguments(<<open, rest::binary>>, stack, current, args)
       when open in [?(, ?[, ?{] do
    take_call_arguments(rest, [call_closer(open) | stack], [current, <<open>>], args)
  end

  defp take_call_arguments(<<close, rest::binary>>, [close | stack], current, args) do
    take_call_arguments(rest, stack, [current, <<close>>], args)
  end

  defp take_call_arguments(<<"\"", rest::binary>>, stack, current, args) do
    {raw, rest} = take_string(rest)
    take_call_arguments(rest, stack, [current, "\"", raw, "\""], args)
  end

  defp take_call_arguments(<<"?\\", escaped, rest::binary>>, stack, current, args) do
    take_call_arguments(rest, stack, [current, "?\\", escaped], args)
  end

  defp take_call_arguments(<<"?", char::utf8, rest::binary>>, stack, current, args) do
    take_call_arguments(rest, stack, [current, "?", char], args)
  end

  defp take_call_arguments(<<char::utf8, rest::binary>>, stack, current, args) do
    take_call_arguments(rest, stack, [current, char], args)
  end

  defp take_call_arguments(<<>>, _stack, _current, _args), do: :error

  defp call_closer(?(), do: ?)
  defp call_closer(?[), do: ?]
  defp call_closer(?{), do: ?}

  # Adjacent literal fragments joined with `<>` are one rendered string. Keep
  # this deliberately narrow: only a literal immediately followed by another
  # literal is coalesced; expressions and other operators remain separate.
  defp take_concat_literals(raw, rest) do
    trimmed = String.trim_leading(rest)
    whitespace_size = byte_size(rest) - byte_size(trimmed)

    case trimmed do
      <<"<>", after_operator::binary>> ->
        after_operator = String.trim_leading(after_operator)

        case after_operator do
          <<"\"", tail::binary>> ->
            {next, tail} = take_string(tail)
            take_concat_literals(raw <> next, tail)

          _ ->
            {raw, rest}
        end

      _ when whitespace_size > 0 ->
        {raw, rest}

      _ ->
        {raw, rest}
    end
  end

  # Prose has a letter, is not a route or URL, and either has a space or is a
  # capitalized word ("Locked"). Lowercase single words are identifiers, event
  # names and CSS modifiers.
  defp copy_literal?(text) do
    Regex.match?(~r/\p{L}/u, text) and not route_like?(text) and
      (Regex.match?(~r/\s/u, text) or Regex.match?(~r/^\p{Lu}\p{Ll}+$/u, text))
  end

  defp route_like?(text) do
    trimmed = String.trim_leading(text)
    String.starts_with?(trimmed, "/") or Regex.match?(~r{^[a-z][a-z0-9+.-]*://}i, trimmed)
  end

  defp unescape(text) do
    text |> String.replace("\\\"", "\"") |> String.replace(~r/\\[ntr]/, " ")
  end

  defp skip_doc_value(<<"~", s, "\"\"\"", rest::binary>>) when s in [?s, ?S] do
    rest |> take_heredoc() |> elem(1)
  end

  defp skip_doc_value(<<"\"\"\"", rest::binary>>), do: rest |> take_heredoc() |> elem(1)
  defp skip_doc_value(<<"\"", rest::binary>>), do: rest |> take_string() |> elem(1)
  defp skip_doc_value(rest), do: rest

  defp skip_sigil(?", rest), do: rest |> take_string() |> elem(1)
  defp skip_sigil(delimiter, rest), do: skip_until(rest, closing(delimiter))

  defp closing(?(), do: ?)
  defp closing(?[), do: ?]
  defp closing(?{), do: ?}
  defp closing(?<), do: ?>
  defp closing(delimiter), do: delimiter

  defp skip_until(<<"\\", _escaped, rest::binary>>, close), do: skip_until(rest, close)
  defp skip_until(<<close, rest::binary>>, close), do: rest
  defp skip_until(<<_byte, rest::binary>>, close), do: skip_until(rest, close)
  defp skip_until(<<>>, _close), do: raise(ArgumentError, "unterminated sigil")

  defp skip_line(rest) do
    case :binary.split(rest, "\n") do
      [_comment, remainder] -> remainder
      [_comment] -> <<>>
    end
  end

  defp drop(binary, prefix),
    do: binary_part(binary, byte_size(prefix), byte_size(binary) - byte_size(prefix))

  # The remainder after `rest`'s opening `"""` (or `'''`) up to the closing
  # delimiter line.
  defp take_heredoc(rest, quotes \\ "\"\"\"") do
    case Regex.run(heredoc_end(quotes), rest, return: :index) do
      [{start, length}] ->
        {binary_part(rest, 0, start),
         binary_part(rest, start + length, byte_size(rest) - start - length)}

      nil ->
        raise ArgumentError, "unterminated heredoc"
    end
  end

  defp heredoc_end("\"\"\""), do: ~r/\n[ \t]*"""/
  defp heredoc_end("'''"), do: ~r/\n[ \t]*'''/

  # The body of a sigil opened with a one-character delimiter (after it), up to the
  # first unescaped `close`, and what follows it. An escaped delimiter is kept as the
  # bare character.
  defp take_sigil_body(rest, close), do: take_sigil_body(rest, close, [])

  defp take_sigil_body(<<"\\", close, rest::binary>>, close, acc),
    do: take_sigil_body(rest, close, [acc, close])

  defp take_sigil_body(<<"\\", char, rest::binary>>, close, acc),
    do: take_sigil_body(rest, close, [acc, "\\", char])

  defp take_sigil_body(<<close, rest::binary>>, close, acc), do: {IO.iodata_to_binary(acc), rest}

  defp take_sigil_body(<<char, rest::binary>>, close, acc),
    do: take_sigil_body(rest, close, [acc, char])

  defp take_sigil_body(<<>>, _close, _acc), do: raise(ArgumentError, "unterminated sigil")

  # The raw body of a double-quoted string (after its opening quote), keeping
  # `#{...}` interpolations whole, and what follows the closing quote.
  defp take_string(rest), do: take_string(rest, [])

  defp take_string(<<"\\", char, rest::binary>>, acc), do: take_string(rest, [acc, "\\", char])

  defp take_string(<<"\#{", rest::binary>>, acc) do
    {expression, rest} = take_balanced(rest)
    take_string(rest, [acc, "\#{", expression, "}"])
  end

  defp take_string(<<"\"", rest::binary>>, acc), do: {IO.iodata_to_binary(acc), rest}
  defp take_string(<<char, rest::binary>>, acc), do: take_string(rest, [acc, char])
  defp take_string(<<>>, _acc), do: raise(ArgumentError, "unterminated string literal")

  # The expression up to the `}` that closes an already-opened `{`, skipping
  # string literals, and what follows it.
  defp take_balanced(rest), do: take_balanced(rest, 1, [])

  defp take_balanced(<<"}", rest::binary>>, 1, acc), do: {IO.iodata_to_binary(acc), rest}

  defp take_balanced(<<"}", rest::binary>>, depth, acc),
    do: take_balanced(rest, depth - 1, [acc, "}"])

  defp take_balanced(<<"{", rest::binary>>, depth, acc),
    do: take_balanced(rest, depth + 1, [acc, "{"])

  defp take_balanced(<<"\"", rest::binary>>, depth, acc) do
    {raw, rest} = take_string(rest)
    take_balanced(rest, depth, [acc, "\"", raw, "\""])
  end

  defp take_balanced(<<char, rest::binary>>, depth, acc),
    do: take_balanced(rest, depth, [acc, char])

  defp take_balanced(<<>>, _depth, _acc), do: raise(ArgumentError, "unterminated expression")

  # Splits a raw string body into its text (interpolations removed) and the
  # expressions inside the `#{...}` interpolations.
  defp split_interpolation(raw), do: split_interpolation(raw, [], [])

  defp split_interpolation(<<"\\", char, rest::binary>>, text, expressions) do
    split_interpolation(rest, [text, "\\", char], expressions)
  end

  defp split_interpolation(<<"\#{", rest::binary>>, text, expressions) do
    {expression, rest} = take_balanced(rest)
    split_interpolation(rest, [text, " "], [expression | expressions])
  end

  defp split_interpolation(<<char, rest::binary>>, text, expressions) do
    split_interpolation(rest, [text, char], expressions)
  end

  defp split_interpolation(<<>>, text, expressions) do
    {IO.iodata_to_binary(text), Enum.reverse(expressions)}
  end

  # HEEx and heredoc bodies. `mode` says what opens an expression: `{` in a
  # `~H` body, `#{` in a plain heredoc such as an email body. Text nodes are
  # collected per line (a hard-wrapped sentence carries on to the next line, see
  # `scan_markup/5`); tags, comments, `<script>`/`<style>` and EEx control
  # tags contribute nothing except the copy attributes of a tag.
  defp markup(body, mode, ctx, acc) do
    body |> remove_preview_block(ctx) |> scan_markup(mode, ctx, [], acc)
  end

  defp scan_markup(<<>>, _mode, _ctx, text, acc), do: flush(text, acc)

  # A line break ends a text node, unless the sentence is hard-wrapped: this line
  # has copy and the next one opens with plain text (not a tag or an expression).
  # Then the text carries on, and `flush/2` still emits one segment per line.
  defp scan_markup(<<"\n", rest::binary>>, mode, ctx, text, acc) do
    if text_continues?(text, rest, mode) do
      scan_markup(rest, mode, ctx, [text, "\n"], acc)
    else
      scan_markup(rest, mode, ctx, [], flush(text, acc))
    end
  end

  defp scan_markup(<<"<!--", rest::binary>>, mode, ctx, text, acc) do
    scan_markup(skip_past(rest, "-->"), mode, ctx, text, acc)
  end

  defp scan_markup(<<"<%!--", rest::binary>>, mode, ctx, text, acc) do
    scan_markup(skip_past(rest, "--%>"), mode, ctx, text, acc)
  end

  # A runtime EEx tag: `<%= expr %>` (or `<%%= expr %>` in an installer template)
  # renders an expression, anything else is control flow.
  defp scan_markup(<<"<%", rest::binary>>, mode, ctx, text, acc) do
    {content, rest} = take_until(rest, "%>")

    acc =
      case content do
        "%=" <> expression -> code(expression, ctx, acc)
        "=" <> expression -> code(expression, ctx, acc)
        _control -> acc
      end

    scan_markup(rest, mode, ctx, [text, " "], acc)
  end

  defp scan_markup(<<"<", rest::binary>> = input, mode, ctx, text, acc) do
    case Regex.run(~r/\A<(script|style)\b.*?<\/\1>/s, input) do
      [element | _] ->
        scan_markup(drop(input, element), mode, ctx, text, acc)

      nil ->
        if Regex.match?(~r/\A[A-Za-z.:\/]/, rest) do
          {acc, rest} = take_tag(rest, ctx, acc)
          scan_markup(rest, mode, ctx, [text, " "], acc)
        else
          scan_markup(rest, mode, ctx, [text, "<"], acc)
        end
    end
  end

  defp scan_markup(<<"{", rest::binary>>, :brace, ctx, text, acc) do
    {expression, rest} = take_balanced(rest)
    scan_markup(rest, :brace, ctx, [text, " "], code(expression, ctx, acc))
  end

  defp scan_markup(<<"\#{", rest::binary>>, :interp, ctx, text, acc) do
    {expression, rest} = take_balanced(rest)
    scan_markup(rest, :interp, ctx, [text, " "], code(expression, ctx, acc))
  end

  defp scan_markup(<<char, rest::binary>>, mode, ctx, text, acc) do
    scan_markup(rest, mode, ctx, [text, char], acc)
  end

  defp text_continues?(text, rest, mode) do
    Regex.match?(~r/\p{L}/u, IO.iodata_to_binary(text)) and plain_text_ahead?(rest, mode)
  end

  # The next line opens with a plain character: not a tag, and not what opens an
  # expression in this mode (`{` in a `~H` body, `#{` in a heredoc).
  defp plain_text_ahead?(rest, :brace), do: Regex.match?(~r/\A[ \t]*[^\s<{]/u, rest)
  defp plain_text_ahead?(rest, :interp), do: Regex.match?(~r/\A[ \t]*(?![#]\{)[^\s<]/u, rest)

  # Emits one segment per line of `text` that has a letter. When two or more
  # lines were carried together they are also emitted as a `{:flow, parts}` item
  # after their segments, for the cross-line match in `scan_lines/3`.
  defp flush(text, acc) do
    parts =
      text
      |> IO.iodata_to_binary()
      |> String.split("\n")
      |> Enum.map(&normalize/1)
      |> Enum.filter(&Regex.match?(~r/\p{L}/u, &1))

    acc = Enum.reduce(parts, acc, &[&1 | &2])

    case parts do
      [_, _ | _] -> [{:flow, parts} | acc]
      _single_or_none -> acc
    end
  end

  defp skip_past(binary, marker) do
    case :binary.split(binary, marker) do
      [_skipped, rest] -> rest
      [_unterminated] -> raise ArgumentError, "unterminated #{marker} comment"
    end
  end

  defp take_single_quoted(rest) do
    case :binary.split(rest, "'") do
      [raw, rest] -> {raw, rest}
      [_unterminated] -> raise ArgumentError, "unterminated single-quoted attribute value"
    end
  end

  defp take_until(binary, marker) do
    case :binary.split(binary, marker) do
      [before, rest] -> {before, rest}
      [_unterminated] -> raise ArgumentError, "unterminated EEx tag"
    end
  end

  # A tag, from just after its `<`. Raw input values are held until the type is
  # known so the value/type attribute order cannot change their semantics.
  defp take_tag(rest, ctx, acc) do
    [name] = Regex.run(~r/\A[^\s>\/{]*/, rest)
    input_tag? = String.downcase(name) == "input"
    input_attrs = %{type: :missing, values: []}
    {acc, rest, input_attrs} = tag_attrs(drop(rest, name), ctx, acc, input_tag?, input_attrs)

    if input_tag? and readable_input_type?(input_attrs.type) do
      acc = Enum.reduce(Enum.reverse(input_attrs.values), acc, &input_value(&1, ctx, &2))
      {acc, rest}
    else
      {acc, rest}
    end
  end

  defp tag_attrs(<<>>, _ctx, _acc, _input_tag?, _input_attrs),
    do: raise(ArgumentError, "unterminated tag")

  defp tag_attrs(<<">", rest::binary>>, _ctx, acc, _input_tag?, input_attrs),
    do: {acc, rest, input_attrs}

  # A root attribute expression such as `{@rest}`.
  defp tag_attrs(<<"{", rest::binary>>, ctx, acc, input_tag?, input_attrs) do
    {_expression, rest} = take_balanced(rest)
    tag_attrs(rest, ctx, acc, input_tag?, input_attrs)
  end

  defp tag_attrs(rest, ctx, acc, input_tag?, input_attrs) do
    case Regex.run(~r/\A([^\s=>\/{"']+)[ \t\r\n]*=[ \t\r\n]*/, rest) do
      [head, name] ->
        attr_rest = drop(rest, head)

        if input_tag? and String.downcase(name) in ["type", "value"] do
          {value, rest} = take_attribute_value(attr_rest)
          input_attrs = remember_input_attribute(input_attrs, String.downcase(name), value)
          tag_attrs(rest, ctx, acc, input_tag?, input_attrs)
        else
          {acc, rest} = attr_value(attr_rest, name in @copy_attrs, ctx, acc)
          tag_attrs(rest, ctx, acc, input_tag?, input_attrs)
        end

      nil ->
        <<_byte, rest::binary>> = rest
        tag_attrs(rest, ctx, acc, input_tag?, input_attrs)
    end
  end

  defp remember_input_attribute(%{type: :missing} = attrs, "type", value),
    do: %{attrs | type: value}

  defp remember_input_attribute(attrs, "type", _value), do: %{attrs | type: :duplicate}

  defp remember_input_attribute(attrs, "value", value),
    do: %{attrs | values: [value | attrs.values]}

  defp readable_input_type?(:missing), do: true

  defp readable_input_type?({:literal, type}), do: readable_input_type_string?(type)

  defp readable_input_type?({:expression, expression}) do
    case direct_string_body(expression) do
      raw when is_binary(raw) -> readable_input_type_string?(unescape(raw))
      _other -> false
    end
  end

  defp readable_input_type?(_type), do: false

  defp readable_input_type_string?(type),
    do: String.downcase(type) not in @non_readable_input_types

  defp attr_value(rest, copy?, ctx, acc) do
    {value, rest} = take_attribute_value(rest)
    {if(copy?, do: copy_attribute_value(value, ctx, acc), else: acc), rest}
  end

  defp take_attribute_value(<<"\"", rest::binary>>) do
    {raw, rest} = take_string(rest)
    {{:literal, raw}, rest}
  end

  defp take_attribute_value(<<"{", rest::binary>>) do
    {expression, rest} = take_balanced(rest)
    {{:expression, expression}, rest}
  end

  # HEEx accepts single-quoted attribute values as literals too.
  defp take_attribute_value(<<"'", rest::binary>>) do
    {raw, rest} = take_single_quoted(rest)
    {{:literal, raw}, rest}
  end

  defp take_attribute_value(rest) do
    [value] = Regex.run(~r/\A[^\s>]*/, rest)
    {{:unquoted, value}, drop(rest, value)}
  end

  defp copy_attribute_value({:literal, raw}, ctx, acc), do: attr_literal(raw, ctx, acc)
  defp copy_attribute_value({:expression, expression}, ctx, acc), do: code(expression, ctx, acc)
  defp copy_attribute_value({:unquoted, _value}, _ctx, acc), do: acc

  defp input_value({:literal, raw}, ctx, acc), do: attr_literal(raw, ctx, acc)
  defp input_value({:expression, expression}, ctx, acc), do: code(expression, ctx, acc)
  defp input_value({:unquoted, raw}, ctx, acc), do: attr_literal(raw, ctx, acc)

  # The value of a copy attribute is copy whatever its shape, unless it is a route.
  defp attr_literal(raw, ctx, acc) do
    {text, expressions} = split_interpolation(raw)
    acc = Enum.reduce(expressions, acc, &code(&1, ctx, &2))
    text = unescape(text)

    if Regex.match?(~r/\p{L}/u, text) and not route_like?(text),
      do: [normalize(text) | acc],
      else: acc
  end

  # The admin chrome previews the host's sign-in screen inside a `<div>` carrying
  # `@preview_marker`; that block is the host's copy and is not scanned (the same
  # carve-out as the glossary guard). Removes the whole balanced `<div>`.
  defp remove_preview_block(body, %{carve_out: true}) do
    with {marker, _length} <- :binary.match(body, @preview_marker),
         [[{open, name_length}] | _] <-
           Enum.reverse(
             Regex.scan(~r/<[A-Za-z][\w.:-]*/, binary_part(body, 0, marker), return: :index)
           ),
         {tag_close, _length} <-
           :binary.match(body, ">", scope: {marker, byte_size(body) - marker}) do
      ensure_div!(binary_part(body, open, name_length))
      close = matching_div_end(body, tag_close + 1)

      body
      |> binary_part(0, open)
      |> Kernel.<>(drop_to(body, close))
      |> remove_preview_block(%{carve_out: true})
    else
      _no_block -> body
    end
  end

  defp remove_preview_block(body, _ctx), do: body

  # The carve-out balances `</div>` tags from the marker element. Any other element
  # would make it exempt the whole enclosing `<div>` and the copy in it, so it raises.
  defp ensure_div!("<div"), do: :ok

  defp ensure_div!(tag) do
    raise ArgumentError,
          "the auth preview marker #{inspect(@preview_marker)} is on #{tag}>, not a <div>: " <>
            "the carve-out would exempt the enclosing <div> and everything in it"
  end

  # Offset just past the `</div>` that balances an already-open `<div>`.
  defp matching_div_end(body, from) do
    tokens = Regex.scan(~r/<div\b|<\/div>/, body, return: :index, offset: from)

    Enum.reduce_while(tokens, 1, fn [{start, length}], depth ->
      case binary_part(body, start, length) do
        "</div>" when depth == 1 -> {:halt, {:closed, start + length}}
        "</div>" -> {:cont, depth - 1}
        _open -> {:cont, depth + 1}
      end
    end)
    |> case do
      {:closed, offset} -> offset
      _unbalanced -> raise ArgumentError, "unbalanced <div> in the auth preview block"
    end
  end

  defp drop_to(body, offset), do: binary_part(body, offset, byte_size(body) - offset)
end

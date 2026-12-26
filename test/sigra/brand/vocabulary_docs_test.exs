defmodule Sigra.Brand.VocabularyDocsTest do
  use ExUnit.Case, async: true
  alias Sigra.Test.Brand.CopyScan

  @moduledoc """
  Doc contract for the brand book vocabulary reconciliation (BCOPY-01) in
  `guides/reference/admin-glossary.md`.

  The glossary carries one H2, "Brand book v2.0 reconciliation", between the
  Canonical Terms rules and the Voice Rubric. Its table reuses the glossary's
  four columns, and every row opens its Context rule cell with "Agrees" or
  "Differs" so the reconciliation is explicit per row.

  What this test pins, and the failure each pin stops:

    * placement: the H1 stays, the H2 occurs once and sits where it should;
    * the row marker: a row cannot say nothing about whether the book and the
      glossary agree;
    * the required terms: every ruling keeps its word in the section;
    * the book's vocabulary: the pinned `brand/brand.json` is read at run time
      and every `voice.terms[].term` must head a row that is marked Agrees or
      Differs, so a term added by a future re-vendoring forces a new row;
    * anchors: a product-truth anchor is a full repo path plus a line number
      (`lib/...` or `test/example/lib/...`). The Voice Rubric's older
      short-name form (a bare file name and a line number) never counts. An
      anchor must name a file that exists, a line inside it, and a line that
      still holds the term the row cites, so a later edit that moves the copy
      turns this test red instead of leaving a stale citation. Every anchor in
      the whole document must also sit on a line that holds a term registered
      for its file, so no single anchor can drift while a sibling anchor still
      passes;
    * row binding: each anchor must also sit on a line holding a term its own
      row registers (`@anchor_rows`), so a row cannot borrow a sibling row's
      line, and every anchored row in the document must have a registration;
    * the anchor floor: the document and the reconciliation section each carry
      their own minimum number of anchors, so a row cannot lose its citation;
    * hygiene: the published document carries no planning citation, and the
      Enforcement column names a test file that exists or the word "editorial".

  Every pure helper below is shown to fail on a planted bad input before its
  verdict on the real section is trusted.
  """

  @glossary "guides/reference/admin-glossary.md"
  @announcement "docs/launch/v1.51/announcement.md"
  @heading "## Brand book v2.0 reconciliation"
  @columns ["Canonical", "Banned synonyms", "Context rule", "Enforcement"]

  # One word or phrase per ruling the section records. A ruling that loses its
  # word from the section fails here.
  @required_terms [
    "Suspended",
    "Deletion scheduled",
    "Deleted",
    "Locked",
    "sign in",
    "revoke",
    "Unconfirmed",
    "Active",
    "Admin (operator)",
    "Review users",
    "Review accounts",
    "Email unconfirmed",
    "Manage sessions"
  ]

  # Fewer full-path anchors than this in the section is a failure.
  @min_anchors 6

  # Fewer full-path anchors than this in the whole document is a failure, so a
  # row cannot lose its citation while the section floor still holds.
  @min_document_anchors 18

  # {term, file}: the document must cite, for the file, at least one line that
  # holds the term. Every anchor in the document must be vouched for by one of
  # these pairs, so an anchor cannot point at a line none of them accounts for.
  @anchor_pairs [
    {"Log in", "test/example/lib/example_web/controllers/session_html.ex"},
    {"auto-unlocks", "lib/sigra/lockout.ex"},
    {"Locked", "lib/sigra/admin/live/user_show_live.ex"},
    {"Locked", "lib/sigra/admin/components.ex"},
    {"Deletion scheduled", "lib/sigra/admin/components.ex"},
    {"Deleted", "lib/sigra/admin/components.ex"},
    {"Active", "lib/sigra/admin/components.ex"},
    {"Unconfirmed", "lib/sigra/admin/components.ex"},
    {"Email unconfirmed", "lib/sigra/admin/live/user_show_live.ex"},
    {"Manage sessions", "lib/sigra/admin/live/user_show_live.ex"},
    {"Active", "lib/sigra/admin/live/index_live.ex"},
    {"Review users", "lib/sigra/admin/live/index_live.ex"},
    {"No users need review.", "lib/sigra/admin/live/index_live.ex"},
    {"Review users", "lib/sigra/admin/components.ex"},
    {"Admin (operator)", "test/example/lib/example/demo/personas.ex"},
    {"Session revoked.", "lib/sigra/admin/live/user_sessions_live.ex"},
    {"All active sessions revoked.", "lib/sigra/admin/live/user_sessions_live.ex"}
  ]

  # {row_marker, [{term, file}]}: the glossary line that opens the row (matched
  # by a distinctive substring) and the terms that row's own anchors may point
  # at. A row that cites a sibling row's line is reported as :unbound, and an
  # anchored line no marker matches is reported as :unregistered_row, so no
  # anchor can borrow a sibling's line or skip registration.
  @anchor_rows [
    {"**sign in** / **sign out** (verbs)",
     [{"Log in", "test/example/lib/example_web/controllers/session_html.ex"}]},
    {"**lock** / **unlock** (state shown as **Locked**)",
     [
       {"Locked", "lib/sigra/admin/live/user_show_live.ex"},
       {"Locked", "lib/sigra/admin/components.ex"},
       {"auto-unlocks", "lib/sigra/lockout.ex"}
     ]},
    {"**Deletion scheduled** (pending-deletion status label)",
     [
       {"Deletion scheduled", "lib/sigra/admin/components.ex"},
       {"Deleted", "lib/sigra/admin/components.ex"}
     ]},
    {"**Active**, **Unconfirmed**, **Locked**, **Deleted** (user status words)",
     [
       {"Active", "lib/sigra/admin/components.ex"},
       {"Unconfirmed", "lib/sigra/admin/components.ex"},
       {"Email unconfirmed", "lib/sigra/admin/live/user_show_live.ex"},
       {"Active", "lib/sigra/admin/live/index_live.ex"}
     ]},
    {"**Admin** (the platform administrator's label)",
     [{"Admin (operator)", "test/example/lib/example/demo/personas.ex"}]},
    {"**Review users** (the action on a flagged-user notice)",
     [
       {"Review users", "lib/sigra/admin/live/index_live.ex"},
       {"No users need review.", "lib/sigra/admin/live/index_live.ex"}
     ]},
    {"**Review users** (in documentation examples)",
     [{"Review users", "lib/sigra/admin/components.ex"}]},
    {"**1. Single-session success flash**",
     [{"Session revoked.", "lib/sigra/admin/live/user_sessions_live.ex"}]},
    {"**2. Multi-session success flash**",
     [{"All active sessions revoked.", "lib/sigra/admin/live/user_sessions_live.ex"}]},
    {"**4. Locked-user summary — current copy**",
     [{"Locked", "lib/sigra/admin/live/user_show_live.ex"}]}
  ]

  # --- file and text helpers ------------------------------------------------

  defp root, do: Path.expand("../../..", __DIR__)
  defp read!(rel), do: root() |> Path.join(rel) |> File.read!()
  defp glossary, do: read!(@glossary)

  defp byte_index!(body, needle) do
    case :binary.match(body, needle) do
      {index, _length} -> index
      :nomatch -> flunk("missing expected text in #{@glossary}: #{inspect(needle)}")
    end
  end

  defp line_count(rel), do: root() |> Path.join(rel) |> File.stream!() |> Enum.count()

  # The 1-based line numbers of `rel` whose text contains `term` (case-sensitive).
  defp term_lines(rel, term) do
    root()
    |> Path.join(rel)
    |> File.stream!()
    |> Stream.with_index(1)
    |> Enum.flat_map(fn {line, number} ->
      if String.contains?(line, term), do: [number], else: []
    end)
    |> MapSet.new()
  end

  # A line of `rel` that holds `term` and not `excluded` — the line a borrowing
  # row would cite. Measured at run time so a planted control built on it
  # survives a later edit that shifts the line.
  defp borrowed_line(rel, term, excluded) do
    excluded_lines = term_lines(rel, excluded)

    case rel |> term_lines(term) |> Enum.sort() |> Enum.find(&(&1 not in excluded_lines)) do
      nil -> flunk("#{rel} has no line holding #{inspect(term)} and not #{inspect(excluded)}")
      line -> line
    end
  end

  # --- pure helpers over a glossary string ------------------------------------

  # The text after the heading line, up to the next H2 or horizontal rule.
  # Returns "" when the heading is absent, so callers assert on the content.
  defp section_slice(content, heading) do
    case :binary.split(content, "\n" <> heading <> "\n") do
      [_before, rest] -> rest |> String.split(~r/\n(?:## |---\n)/, parts: 2) |> hd()
      [_whole] -> ""
    end
  end

  # The terms from `terms` that `slice` does not contain.
  defp missing_terms(slice, terms), do: Enum.reject(terms, &String.contains?(slice, &1))

  # The cells of one table line. Cells carry no pipe character.
  defp cells(line) do
    line |> String.trim() |> String.trim("|") |> String.split("|") |> Enum.map(&String.trim/1)
  end

  defp table_rows(slice) do
    slice
    |> String.split("\n")
    |> Enum.filter(&String.starts_with?(&1, "|"))
    |> Enum.map(&cells/1)
  end

  defp separator?(cells) do
    cells != [] and Enum.all?(cells, &Regex.match?(~r/^:?-{3,}:?$/, &1))
  end

  defp body_rows(slice) do
    slice |> table_rows() |> Enum.reject(&(&1 == @columns or separator?(&1)))
  end

  defp marked?([_canonical, _banned, rule, _enforcement]),
    do: Regex.match?(~r/^(?:Agrees|Differs)\b/, rule)

  defp marked?(_cells), do: false

  # The Canonical cell of every body row whose Context rule does not open with
  # "Agrees" or "Differs".
  defp row_marker_violations(slice) do
    for cells <- body_rows(slice), not marked?(cells), do: List.first(cells)
  end

  # Full-repo-path anchors: `lib/...` or `test/example/lib/...`, a `.ex` or
  # `.exs` file, a colon and a line number. The lookbehind keeps a longer path
  # from matching on its tail (`priv/lib/x.ex:3`).
  defp anchor_regex do
    ~r{(?<![A-Za-z0-9_/.\-])((?:test/example/lib|lib)/[A-Za-z0-9_/]+\.exs?):(\d+)}
  end

  defp anchors(text) do
    anchor_regex()
    |> Regex.scan(text)
    |> Enum.map(fn [_whole, file, line] -> {file, String.to_integer(line)} end)
  end

  # The short-name form (a bare file name and a line number), which names no
  # directory and so cannot be checked.
  defp short_anchors(text) do
    ~r/(?<![A-Za-z0-9_\/.\-])[A-Za-z0-9_]+\.exs?:\d+/
    |> Regex.scan(text)
    |> List.flatten()
  end

  # Anchors that do not point at a real line of a real file.
  defp bad_anchors(text) do
    for {file, line} <- anchors(text),
        problem = anchor_problem(file, line),
        do: {file, line, problem}
  end

  defp anchor_problem(file, line) do
    cond do
      not File.regular?(Path.join(root(), file)) -> :missing_file
      line < 1 or line > line_count(file) -> :line_out_of_range
      true -> nil
    end
  end

  # How many anchors short of `minimum` the text is (0 when it has enough).
  defp anchor_shortfall(text, minimum), do: max(minimum - length(anchors(text)), 0)

  # The anchors in `text` that name `file` at one of `lines`.
  defp anchor_hits(text, file, lines) do
    for {anchor_file, line} = anchor <- anchors(text),
        anchor_file == file,
        line in lines,
        do: anchor
  end

  # Anchors whose line holds none of the pair terms registered for their file.
  # An anchor that drifts off its line, or that no pair vouches for, is listed.
  defp unverified_anchors(text, pairs) do
    for {file, line} = anchor <- anchors(text),
        not Enum.any?(pairs, fn {term, pair_file} ->
          pair_file == file and line in term_lines(file, term)
        end),
        do: anchor
  end

  # Row-bound anchor violations. Every line carrying an anchor must match one
  # row registration; each anchor on it must then point at a line holding one of
  # that row's own registered terms, so a row cannot borrow a sibling's line.
  # A line no marker matches is reported as {:unregistered_row, line, anchors};
  # an anchor its own row does not register is {:unbound, line, file, anchor_line}.
  defp row_anchor_violations(text, registrations) do
    text
    |> String.split("\n")
    |> Enum.with_index(1)
    |> Enum.flat_map(fn {line, number} ->
      case anchors(line) do
        [] ->
          []

        line_anchors ->
          case Enum.find(registrations, fn {marker, _pairs} -> String.contains?(line, marker) end) do
            nil ->
              [{:unregistered_row, number, line_anchors}]

            {_marker, pairs} ->
              for {file, anchor_line} <- line_anchors,
                  not Enum.any?(pairs, fn {term, pair_file} ->
                    pair_file == file and anchor_line in term_lines(file, term)
                  end),
                  do: {:unbound, number, file, anchor_line}
          end
      end
    end)
  end

  # Planning citations that do not belong in a published guide.
  # WR-07: the original pattern was `Plan 259|\.planning|ADR 0`, which only caught
  # those exact literals — a "Plan 277-04" or "ADR 12" citation passed. Match any
  # plan number and any ADR number instead of one hard-coded instance of each.
  defp forbidden_citations(slice) do
    ~r/Plan \d+|\.planning|ADR \d+/ |> Regex.scan(slice) |> List.flatten()
  end

  # A test file path, as written in an Enforcement cell.
  defp test_path_regex, do: ~r{test/[A-Za-z0-9_/.\-]+\.exs}

  defp test_paths(text),
    do: test_path_regex() |> Regex.scan(text) |> List.flatten() |> Enum.uniq()

  # Paths in `paths` that are not regular files under the repo root.
  defp missing_files(paths), do: Enum.reject(paths, &File.regular?(Path.join(root(), &1)))

  # Enforcement cells that name neither a test file path nor the word
  # "editorial".
  defp enforcement_violations(slice) do
    for [canonical, _banned, _rule, enforcement] <- body_rows(slice),
        not String.contains?(enforcement, "editorial"),
        not Regex.match?(test_path_regex(), enforcement),
        do: canonical
  end

  # Every test path named in an Enforcement cell of the section.
  defp enforcement_paths(slice) do
    for [_canonical, _banned, _rule, enforcement] <- body_rows(slice),
        path <- test_paths(enforcement),
        uniq: true,
        do: path
  end

  # The book's terms, read from the pinned `brand/brand.json` at run time so a
  # re-vendored book is handled without editing this test.
  defp book_terms do
    "brand/brand.json"
    |> read!()
    |> JSON.decode!()
    |> get_in(["voice", "terms"])
    |> Enum.map(& &1["term"])
  end

  # Lowercase, straight apostrophes, and no emphasis or code markers, so a term
  # the book writes with a curly apostrophe matches a cell that says
  # "**Confirm it's you again**".
  defp normalize(text) do
    text
    |> String.downcase()
    |> String.replace(["\u2019", "\u2018"], "'")
    |> String.replace(["*", "`"], "")
  end

  defp contains_phrase?(normalized_cell, normalized_part) do
    Regex.match?(
      Regex.compile!(
        "(?<![[:alnum:]])" <> Regex.escape(normalized_part) <> "(?![[:alnum:]])",
        "u"
      ),
      normalized_cell
    )
  end

  # The terms for which no row of `slice` has every part (a term written
  # "A, b" has two parts) in its Canonical cell while its Context rule opens
  # with Agrees or Differs.
  defp uncovered_terms(slice, terms) do
    headings =
      for [canonical | _rest] = cells <- body_rows(slice),
          marked?(cells),
          do: normalize(canonical)

    Enum.reject(terms, fn term ->
      parts = term |> String.split(", ") |> Enum.map(&normalize/1)

      Enum.any?(headings, fn heading -> Enum.all?(parts, &contains_phrase?(heading, &1)) end)
    end)
  end

  # --- tests -----------------------------------------------------------------

  describe "placement" do
    test "keeps the H1 and places the reconciliation once, between Canonical Terms and Voice Rubric" do
      # Arrange
      content = glossary()
      heading = "\n" <> @heading <> "\n"

      # Act
      first_line = content |> String.split("\n") |> hd()
      occurrences = length(:binary.matches(content, heading))

      # Assert
      assert first_line == "# Admin Glossary"
      assert occurrences == 1

      canonical = byte_index!(content, "\n## Canonical Terms\n")
      security = byte_index!(content, "**Security idiom exception:**")
      here = byte_index!(content, heading)
      voice = byte_index!(content, "\n## Voice Rubric\n")

      assert canonical < security
      assert security < here
      assert here < voice
    end
  end

  describe "table shape" do
    test "the section carries the four-column header and at least one body row" do
      # Arrange
      slice = section_slice(glossary(), @heading)

      # Act
      rows = table_rows(slice)

      # Assert
      assert slice != "", "the section #{inspect(@heading)} is missing from #{@glossary}"
      assert @columns in rows, "the four-column header is missing: #{inspect(@columns)}"
      assert body_rows(slice) != []
    end

    test "every table row opens its Context rule with Agrees or Differs" do
      # Arrange
      slice = section_slice(glossary(), @heading)

      # Act
      violations = row_marker_violations(slice)

      # Assert
      assert slice != ""
      assert violations == [], "rows without an Agrees/Differs marker: #{inspect(violations)}"
    end

    test "planted control: a row without the marker is reported" do
      # Arrange
      slice = """
      | Canonical | Banned synonyms | Context rule | Enforcement |
      |-----------|-----------------|--------------|-------------|
      | **marked** | x | Agrees with the book. | editorial |
      | **also marked** | x | Differs from the book. | editorial |
      | **planted** | x | All surfaces: no marker here. | editorial |
      """

      # Act
      violations = row_marker_violations(slice)

      # Assert
      assert violations == ["**planted**"]
    end
  end

  describe "required terms" do
    test "the section holds a word for every ruling" do
      # Arrange
      slice = section_slice(glossary(), @heading)

      # Act
      missing = missing_terms(slice, @required_terms)

      # Assert
      assert slice != ""
      assert missing == [], "rulings missing from the section: #{inspect(missing)}"
    end

    test "planted control: an in-memory section that omits one term reports exactly that term" do
      # Arrange
      slice = @required_terms |> List.delete("Locked") |> Enum.join(", ")

      # Act
      missing = missing_terms(slice, @required_terms)

      # Assert
      assert missing == ["Locked"]
    end
  end

  describe "the book's vocabulary" do
    test "the pinned brand.json lists terms, and none is blank" do
      # Arrange / Act
      terms = book_terms()

      # Assert
      assert terms != []
      assert Enum.all?(terms, &(is_binary(&1) and String.trim(&1) != ""))
    end

    test "every voice.terms term heads a row marked Agrees or Differs" do
      # Arrange
      slice = section_slice(glossary(), @heading)

      # Act
      uncovered = uncovered_terms(slice, book_terms())

      # Assert
      assert slice != ""

      assert uncovered == [],
             "book terms with no Agrees/Differs row in the section: #{inspect(uncovered)}"
    end

    test "planted control: a term the section lacks is reported" do
      # Arrange
      slice = section_slice(glossary(), @heading)
      terms = book_terms() ++ ["Zzz planted term"]

      # Act
      uncovered = uncovered_terms(slice, terms)

      # Assert
      assert uncovered == ["Zzz planted term"]
    end

    test "planted control: a row whose marker word is replaced is no longer coverage" do
      # Arrange
      slice = section_slice(glossary(), @heading)
      term = "Passkey"
      pattern = ~r/^(\|[^|]*\|[^|]*\| *)(?:Agrees|Differs)/

      broken =
        slice
        |> String.split("\n")
        |> Enum.map(fn line ->
          if String.starts_with?(line, "| **passkey**") do
            Regex.replace(pattern, line, "\\1Unmarked")
          else
            line
          end
        end)
        |> Enum.join("\n")

      # Act
      uncovered_before = uncovered_terms(slice, [term])
      uncovered_after = uncovered_terms(broken, [term])

      # Assert
      assert uncovered_before == []
      assert broken != slice
      assert uncovered_after == [term]
    end

    test "matching ignores case, emphasis markers and the curly apostrophe" do
      # Arrange
      slice = """
      | Canonical | Banned synonyms | Context rule | Enforcement |
      |-----------|-----------------|--------------|-------------|
      | **Confirm it's you again** (prompt) | x | Differs. | editorial |
      | **sign in** / **sign out** (verbs) | x | Agrees. | editorial |
      """

      # Act
      uncovered = uncovered_terms(slice, ["Confirm it\u2019s you again", "Sign in, sign out"])

      # Assert
      assert uncovered == []
    end

    test "a term inside a longer word does not count" do
      # Arrange
      slice = """
      | Canonical | Banned synonyms | Context rule | Enforcement |
      |-----------|-----------------|--------------|-------------|
      | **Review users** | x | Agrees. | editorial |
      """

      # Act
      uncovered = uncovered_terms(slice, ["User"])

      # Assert
      assert uncovered == ["User"]
    end
  end

  describe "anchors" do
    test "every anchor names a file that exists and a line inside it" do
      # Arrange
      content = glossary()

      # Act
      bad = bad_anchors(content)

      # Assert
      assert content != ""
      assert bad == [], "anchors that do not resolve: #{inspect(bad)}"
    end

    test "planted control: a line past the end of a real file and a missing file are both reported" do
      # Arrange
      text =
        "`lib/sigra/admin/live/user_show_live.ex:99999` and `lib/sigra/admin/live/no_such_file.ex:3`"

      # Act
      bad = bad_anchors(text)

      # Assert
      assert {"lib/sigra/admin/live/user_show_live.ex", 99_999, :line_out_of_range} in bad
      assert {"lib/sigra/admin/live/no_such_file.ex", 3, :missing_file} in bad
    end

    test "the section carries at least the minimum number of anchors" do
      # Arrange
      slice = section_slice(glossary(), @heading)

      # Act
      shortfall = anchor_shortfall(slice, @min_anchors)

      # Assert
      assert slice != ""

      assert shortfall == 0,
             "the section has #{length(anchors(slice))} anchors, #{shortfall} short of #{@min_anchors}"
    end

    test "planted control: a section with no anchors reports the whole minimum as a shortfall" do
      # Arrange
      slice = "A section that cites user_show_live.ex:81 in the short form and nothing else."

      # Act
      shortfall = anchor_shortfall(slice, @min_anchors)

      # Assert
      assert shortfall == @min_anchors
    end

    test "the document carries at least the minimum number of anchors" do
      # Arrange
      content = glossary()

      # Act
      shortfall = anchor_shortfall(content, @min_document_anchors)

      # Assert
      assert content != ""

      assert shortfall == 0,
             "the document has #{length(anchors(content))} anchors, " <>
               "#{shortfall} short of #{@min_document_anchors}"
    end

    test "planted control: a document with fewer anchors than the minimum reports the shortfall" do
      # Arrange
      text = "Only one citation: `lib/sigra/lockout.ex:8`."

      # Act
      shortfall = anchor_shortfall(text, @min_document_anchors)

      # Assert
      assert shortfall == @min_document_anchors - 1
    end

    test "the document uses full repo paths, never the short-name form" do
      # Arrange
      content = glossary()

      # Act
      short = short_anchors(content)

      # Assert
      assert content != ""
      assert short == [], "short-name anchors cannot be checked: #{inspect(short)}"
    end

    test "planted control: the short-name form is reported and a full path is not" do
      # Arrange
      text = "short user_show_live.ex:81 and full `lib/sigra/admin/live/user_show_live.ex:81`"

      # Act
      short = short_anchors(text)

      # Assert
      assert short == ["user_show_live.ex:81"]
    end

    test "every anchor in the document sits on a line that holds a registered term" do
      # Arrange
      content = glossary()

      # Act
      unverified = unverified_anchors(content, @anchor_pairs)

      # Assert
      assert content != ""

      assert unverified == [],
             "anchors on a line that holds none of the registered terms for that file: #{inspect(unverified)}"
    end

    test "planted control: an anchor that drifted off its line, or sits in an unregistered file, is listed" do
      # Arrange
      drifted = "lib/sigra/admin/live/user_show_live.ex"

      lines =
        Enum.reduce(@anchor_pairs, MapSet.new(), fn
          {term, ^drifted}, acc -> MapSet.union(acc, term_lines(drifted, term))
          _pair, acc -> acc
        end)

      off = Enum.find(1..line_count(drifted), &(&1 not in lines))
      text = "`#{drifted}:#{off}` and `lib/sigra/admin/live/audit_index_live.ex:1`"

      # Act
      unverified = unverified_anchors(text, @anchor_pairs)

      # Assert
      assert unverified == [{drifted, off}, {"lib/sigra/admin/live/audit_index_live.ex", 1}]
    end

    test "each cited term sits on a line the document actually cites" do
      # Arrange
      content = glossary()

      for {term, file} <- @anchor_pairs do
        # Act
        lines = term_lines(file, term)
        hits = anchor_hits(content, file, lines)

        # Assert
        assert MapSet.size(lines) > 0, "#{file} no longer contains #{inspect(term)}"

        assert hits != [],
               "no anchor in the document points at a line of #{file} that contains #{inspect(term)}; " <>
                 "the lines that do are #{inspect(Enum.sort(lines))}"
      end
    end

    test "planted control: for every cited pair, an anchor to a line that lacks the term reports a miss" do
      for {term, file} <- @anchor_pairs do
        # Arrange
        lines = term_lines(file, term)
        lacking = Enum.find(1..line_count(file), &(&1 not in lines))
        text = "`#{file}:#{lacking}`"

        # Act
        hits = anchor_hits(text, file, lines)

        # Assert
        assert MapSet.size(lines) > 0, "#{file} no longer contains #{inspect(term)}"
        assert hits == [], "a line without #{inspect(term)} was accepted as an anchor in #{file}"
      end
    end

    test "every anchor sits on a line holding a term its own row registers" do
      # Arrange
      content = glossary()

      # Act
      violations = row_anchor_violations(content, @anchor_rows)

      # Assert
      assert content != ""

      assert violations == [],
             "anchors its own row does not register: #{inspect(violations)}"
    end

    test "planted control: a row that cites a sibling row's line is reported as unbound" do
      # Arrange
      registrations = [
        {"**row A**", [{"Active", "lib/sigra/admin/components.ex"}]},
        {"**row B**", [{"Deleted", "lib/sigra/admin/components.ex"}]}
      ]

      # Row B cites row A's line, which holds "Active" and not "Deleted". The
      # line is measured from the file, so the control survives a later edit
      # that shifts it (only the real anchor is then out of date).
      borrowed = borrowed_line("lib/sigra/admin/components.ex", "Active", "Deleted")

      text = """
      | **row A** | x | Agrees. | `lib/sigra/admin/components.ex:#{borrowed}` |
      | **row B** | x | Agrees. | `lib/sigra/admin/components.ex:#{borrowed}` |
      """

      # Act
      violations = row_anchor_violations(text, registrations)

      # Assert
      assert violations == [{:unbound, 2, "lib/sigra/admin/components.ex", borrowed}]
    end

    test "planted control: an anchored line with no row registration is reported" do
      # Arrange
      registrations = [{"**row A**", [{"Active", "lib/sigra/admin/components.ex"}]}]
      text = "Loose prose citing `lib/sigra/admin/components.ex:1471`."

      # Act
      violations = row_anchor_violations(text, registrations)

      # Assert
      assert violations == [{:unregistered_row, 1, [{"lib/sigra/admin/components.ex", 1471}]}]
    end

    test "the row registry matches every anchored row in the document" do
      # Arrange
      lines = glossary() |> String.split("\n")

      # Act
      matched =
        for line <- lines,
            anchors(line) != [],
            {marker, _pairs} <- @anchor_rows,
            String.contains?(line, marker),
            uniq: true,
            do: marker

      # Assert
      missing = Enum.reject(Enum.map(@anchor_rows, &elem(&1, 0)), &(&1 in matched))

      assert length(matched) == length(@anchor_rows),
             "registered rows missing from the document: #{inspect(missing)}"
    end
  end

  describe "published-text hygiene" do
    test "the document cites no plan, planning path or decision record" do
      # Arrange
      content = glossary()

      # Act
      citations = forbidden_citations(content)

      # Assert
      assert content != ""
      assert citations == [], "planning citations in a published guide: #{inspect(citations)}"
    end

    test "planted control: a plan number, a planning path and a decision number are flagged" do
      # Arrange
      text = "Plan 259-08 says so, see .planning/x.md and ADR 005."

      # Act
      citations = forbidden_citations(text)

      # Assert
      # WR-07 widened the pattern from `ADR 0` to `ADR \d+`, so the captured span is
      # the whole decision number. The control still proves a decision number is flagged.
      assert citations == ["Plan 259", ".planning", "ADR 005"]
    end

    test "every Enforcement cell names an existing test file or the word editorial" do
      # Arrange
      slice = section_slice(glossary(), @heading)

      # Act
      unnamed = enforcement_violations(slice)
      paths = enforcement_paths(slice)
      missing = missing_files(paths)

      # Assert
      assert slice != ""

      assert unnamed == [],
             "Enforcement cells naming neither a test file nor 'editorial': #{inspect(unnamed)}"

      assert paths != []
      assert missing == [], "Enforcement test paths that do not exist: #{inspect(missing)}"
    end

    test "planted control: a test path that does not exist and a cell with no enforcement are reported" do
      # Arrange
      slice = """
      | Canonical | Banned synonyms | Context rule | Enforcement |
      |-----------|-----------------|--------------|-------------|
      | **real** | x | Agrees. | test/sigra/brand/copy_contract_test.exs |
      | **fake** | x | Agrees. | test/sigra/brand/no_such_test.exs |
      | **vague** | x | Agrees. | somebody checks it |
      """

      # Act
      missing = slice |> enforcement_paths() |> missing_files()
      unnamed = enforcement_violations(slice)

      # Assert
      assert missing == ["test/sigra/brand/no_such_test.exs"]
      assert unnamed == ["**vague**"]
    end
  end

  describe "release announcement" do
    test "the local draft passes the existing brand-book lexicon scanner" do
      lines = read!(@announcement) |> String.split("\n")

      assert CopyScan.scan_lines(:lexicon, @announcement, lines) == []
    end
  end
end

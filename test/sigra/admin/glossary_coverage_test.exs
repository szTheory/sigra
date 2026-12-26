defmodule Sigra.Admin.GlossaryCoverageTest do
  use ExUnit.Case, async: true

  @moduledoc """
  Holds both directions of the glossary coverage rule (LANG-01).

  The boundary that makes "every noun a shipped admin surface displays resolves
  to a glossary entry" satisfiable is written in `guides/reference/admin-glossary.md`
  itself: a noun naming a product entity, a lifecycle state, an operator action or
  a concept the operator must tell apart from a sibling needs an entry, and
  interface chrome does not. The rule's closing sentence is asserted here so the
  boundary cannot be dropped from the document.

  Direction one — coverage: every noun in `@domain_nouns` (the nouns the admin
  copy sweep measured as displayed) appears in a Canonical cell.

  Direction two — the exclusion list does not rot: every word in the committed
  `### Excluded chrome words` block still appears in at least one copy segment of
  `CopyScan.files_for(:admin)`, so a word cannot linger on the list after the
  surfaces stop displaying it.

  Both assertions are paired with a planted control: a noun that matches no cell
  is reported, and a word that appears in no copy segment is reported.
  """

  alias Sigra.Test.Brand.CopyScan

  @glossary "guides/reference/admin-glossary.md"
  @rule_sentence "Interface chrome is out of scope."
  @exclusion_heading "### Excluded chrome words"
  @canonical_heading "## Canonical Terms"
  @columns ["Canonical", "Banned synonyms", "Context rule", "Enforcement"]

  # The two detection terms LANG-03 keeps apart: Sigra's own detection event and
  # a user's assertion that a sign-in was not theirs.
  @detection_term "suspicious sign-in"
  @report_term "sign-in report"

  # The nouns the admin copy sweep measured as displayed on a shipped surface.
  # Nouns the sweep measured as absent are deliberately not here: network, known
  # device, backup codes, magic link, your app, role, permission, sign out (as a
  # phrase) and sign-in report all name no shipped admin surface.
  @domain_nouns [
    "actor",
    "activity",
    "audit history",
    "branding",
    "delete",
    "device",
    "event",
    "impersonation",
    "invitation",
    "IP address",
    "lockout",
    "logo",
    "MFA",
    "organization",
    "Org ·",
    "outcome",
    "palette",
    "passkey",
    "remove",
    "revoke",
    "scheduled deletion",
    "scope",
    "session",
    "sign in",
    "sign-in",
    "sign-in preview",
    "suspend",
    "suspicious sign-in",
    "theme",
    "user",
    "user health"
  ]

  # The committed chrome boundary. `back` is deliberately absent: at this HEAD it
  # appears only inside a `@doc` example, which CopyScan correctly skips, so no
  # shipped admin surface displays it and the anti-staleness direction would
  # reject it as a stale entry.
  @excluded_words [
    "page",
    "search",
    "clear",
    "open",
    "showing",
    "total",
    "name",
    "email",
    "type",
    "filter",
    "quick filters",
    "more filters",
    "export",
    "CSV",
    "prefix",
    "occurred"
  ]

  describe "the coverage rule is written in the document" do
    test "the glossary carries the boundary and its closing sentence" do
      content = glossary()

      assert content =~ "\n## Coverage Rule\n"
      assert content =~ @rule_sentence
      assert content =~ "\n" <> @exclusion_heading <> "\n"
    end
  end

  describe "coverage: every displayed domain noun resolves to a Canonical cell" do
    test "each @domain_nouns entry appears in a Canonical cell" do
      uncovered = uncovered_nouns(glossary(), @domain_nouns)

      assert uncovered == [],
             "domain nouns with no Canonical cell: #{inspect(uncovered)}"
    end

    test "planted control: a noun that matches no cell is reported" do
      assert uncovered_nouns(glossary(), ["zzz planted noun"]) == ["zzz planted noun"]
    end
  end

  describe "the committed exclusion block" do
    test "parses to exactly the committed words" do
      assert excluded_words(glossary()) == @excluded_words
    end

    test "every excluded word still appears in shipped admin copy" do
      segments = copy_segments()
      stale = stale_words(@excluded_words, segments)

      assert segments != []
      assert stale == [], "excluded chrome words no shipped surface displays: #{inspect(stale)}"
    end

    test "planted control: a word that appears in no copy segment is reported" do
      assert stale_words(["zzzplantedword"], copy_segments()) == ["zzzplantedword"]
    end
  end

  describe "LANG-03: the two detection terms stay separate" do
    test "suspicious sign-in and sign-in report each head a row with its own predicate" do
      text = glossary()
      detection = row_for(text, @detection_term)
      report = row_for(text, @report_term)

      assert detection != nil, "no row heads #{inspect(@detection_term)}"
      assert report != nil, "no row heads #{inspect(@report_term)}"

      detection_rule = Enum.at(detection, 2)
      report_rule = Enum.at(report, 2)

      refute detection_rule == report_rule, "the two detection terms share one definition"
      assert detection_rule =~ ~r/detection event/i
      assert report_rule =~ ~r/user's assertion/i
    end

    test "the sign-in report row does not define itself as detection" do
      report = row_for(glossary(), @report_term)

      assert report != nil

      report_rule = Enum.at(report, 2)
      refute report_rule =~ ~r/new IP/i
      refute report_rule =~ ~r/detected/i
    end

    test "the shipped suspicious sign-in label is pinned" do
      line =
        root()
        |> Path.join("lib/sigra/admin/audit/presenter.ex")
        |> File.read!()
        |> String.split("\n")
        |> Enum.at(47)

      assert line ==
               ~s'  defp action_label("security.suspicious_login"), do: "Suspicious sign-in detected"'
    end

    test "no admin surface claims a sign-in report" do
      claiming = Enum.filter(copy_segments(), &Regex.match?(~r/sign-in report/i, &1))

      assert claiming == [],
             "an admin surface shows a sign-in report that does not ship: #{inspect(claiming)}"
    end
  end

  # ---------------------------------------------------------------------------
  # Helpers
  # ---------------------------------------------------------------------------

  defp root, do: Path.expand("../../..", __DIR__)
  defp read!(rel), do: root() |> Path.join(rel) |> File.read!()
  defp glossary, do: read!(@glossary)

  # The cells of one table line. Cells carry no pipe character.
  defp cells(line) do
    line |> String.trim() |> String.trim("|") |> String.split("|") |> Enum.map(&String.trim/1)
  end

  defp separator?(cells) do
    cells != [] and Enum.all?(cells, &Regex.match?(~r/^:?-{3,}:?$/, &1))
  end

  # The cells of the one body row whose Canonical cell starts with `**term**`.
  defp row_for(text, term) do
    prefix = "**" <> term <> "**"

    text
    |> body_rows()
    |> Enum.find(fn [first | _rest] -> String.starts_with?(first, prefix) end)
  end

  # The trimmed Canonical cell of every body row of every four-column table
  # **inside the Canonical Terms section**.
  #
  # WR-04: this used to scan every four-column table in the document, including the
  # brand-book reconciliation table — whose rows say things like "the glossary has no
  # row for this term". That made a noun look covered by a row that explicitly says it
  # is not. Scoping to the authority section is what makes the coverage claim mean
  # what it says.
  defp canonical_cells(text) do
    text
    |> canonical_section()
    |> body_rows()
    |> Enum.map(&hd/1)
  end

  # The Canonical Terms section: from its heading to the next level-2 heading.
  defp canonical_section(text) do
    text
    |> String.split("\n")
    |> Enum.drop_while(&(String.trim(&1) != @canonical_heading))
    |> case do
      [] ->
        ""

      [_heading | rest] ->
        rest |> Enum.take_while(&(not String.starts_with?(&1, "## "))) |> Enum.join("\n")
    end
  end

  defp body_rows(text) do
    text
    |> String.split("\n")
    |> Enum.filter(&String.starts_with?(&1, "|"))
    |> Enum.map(&cells/1)
    |> Enum.reject(&(length(&1) != 4 or &1 == @columns or separator?(&1)))
  end

  # The nouns from `nouns` that no Canonical cell contains, case-insensitively.
  defp uncovered_nouns(text, nouns) do
    cells = canonical_cells(text) |> Enum.map(&String.downcase/1)

    Enum.reject(nouns, fn noun ->
      down = String.downcase(noun)
      Enum.any?(cells, &String.contains?(&1, down))
    end)
  end

  # The lines of the fenced block under the exclusion heading.
  defp excluded_words(text) do
    lines = String.split(text, "\n")

    case Enum.find_index(lines, &(String.trim(&1) == @exclusion_heading)) do
      nil ->
        []

      index ->
        lines
        |> Enum.drop(index + 1)
        |> fenced_lines()
    end
  end

  defp fenced_lines(lines) do
    case Enum.find_index(lines, &String.starts_with?(String.trim(&1), "```")) do
      nil ->
        []

      open ->
        lines
        |> Enum.drop(open + 1)
        |> Enum.take_while(&(not String.starts_with?(String.trim(&1), "```")))
        |> Enum.map(&String.trim/1)
        |> Enum.reject(&(&1 == ""))
    end
  end

  # Every copy segment the admin scope scans, in file order.
  defp copy_segments do
    for file <- CopyScan.files_for(:admin),
        segment <-
          CopyScan.copy_segments(
            :admin,
            file,
            root() |> Path.join(file) |> File.read!() |> String.split("\n")
          ),
        do: segment
  end

  # The words from `words` that no copy segment displays as a whole word.
  defp stale_words(words, segments) do
    Enum.reject(words, fn word ->
      pattern =
        Regex.compile!("(?<![[:alnum:]])" <> Regex.escape(word) <> "(?![[:alnum:]])", "iu")

      Enum.any?(segments, &Regex.match?(pattern, &1))
    end)
  end
end

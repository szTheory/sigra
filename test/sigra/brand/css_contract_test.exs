defmodule Sigra.Brand.CssContractTest do
  @moduledoc """
  BTOK-06, BTOK-08: the shipped admin stylesheet applies the book's typographic
  rules through tokens and existing selectors, with no new class.

  The assertions read declaration text, not substrings, from comment-stripped CSS:
  `rule_bodies/2` returns the declaration body of every rule whose selector list
  contains a selector exactly (the stylesheet nests rules inside `@layer` and
  `@media`, and a selector list such as `.sg-admin-shell :is(button, input)` holds
  commas inside parentheses, so the split is on top-level commas only). Each
  assertion first requires a non-empty result, so a selector that is renamed or
  dropped fails loudly instead of passing on nothing.

  Every check is a pure function over in-memory text, so each one is shown to fail
  on a planted stylesheet that lacks its rule (the `css_gap.ex` pattern).

  Token values are not tested here: `token_migration_test.exs` pins them against
  the reviewed table, and `token_parity_test.exs` pins the four-place rules. This
  file pins which selectors read the tokens.
  """

  use ExUnit.Case, async: true

  alias Sigra.Test.Brand.CssContrast

  @grouping_at_rules ["@media", "@layer", "@supports", "@container"]

  @font_tokens %{
    "--sg-font-sans" => "inherit",
    "--sg-font-mono" => "ui-monospace, 'SF Mono', Consolas, monospace"
  }

  setup_all do
    css = CssContrast.read_css()
    %{css: css, blocks: CssContrast.blocks(css)}
  end

  describe "the rule reader" do
    test "finds a rule nested in @layer and @media, and reads a selector list with commas inside parentheses" do
      css = """
      @layer sg-components {
        @media (min-width: 640px) {
          .a, .b:is(.x, .y) { color: red; margin: 0 }
        }
        .c { color: blue }
      }
      """

      assert rule_bodies(css, ".a") |> Enum.map(&declarations/1) == [
               [{"color", "red"}, {"margin", "0"}]
             ]

      assert rule_bodies(css, ".b:is(.x, .y)") != []
      assert rule_bodies(css, ".x") == []
      assert rule_bodies(css, ".c") |> Enum.map(&declarations/1) == [[{"color", "blue"}]]
    end

    test "returns no body for a selector that is absent, so every assertion below can fail" do
      css = ".sg-btn { color: red; }"

      assert rule_bodies(css, ".sg-absent") == []
      refute declares?(css, ".sg-absent", "font-family", "inherit")
      refute declares?(css, ".sg-btn", "font-family", "inherit")
    end

    test "ignores a selector or declaration that appears only inside a comment" do
      css = "/* .sg-code { font-family: var(--sg-font-mono); } */\n.sg-btn { color: red; }"

      assert rule_bodies(css, ".sg-code") == []
      refute declares?(css, ".sg-code", "font-family", "var(--sg-font-mono)")
    end

    test "reads the real stylesheet (a parse that yields nothing must not pass)", %{css: css} do
      assert rule_bodies(css, ":root") != []
      assert rule_bodies(css, ".sg-btn") != []
    end
  end

  describe "font tokens (BTOK-06)" do
    test "the light :root declares each token once with the shipped default; no theme block restates it",
         %{blocks: blocks} do
      for {token, value} <- @font_tokens do
        assert Enum.count(blocks.root, &(elem(&1, 0) == token)) == 1,
               "#{token} must be declared exactly once in the light :root"

        assert List.keyfind(blocks.root, token, 0) == {token, value}
      end

      for place <- [:root_dark, :explicit_light, :explicit_dark] do
        declared = Map.fetch!(blocks, place)
        refute declared == [], "the #{place} block parsed to nothing; the parse is broken"

        for token <- Map.keys(@font_tokens) do
          assert List.keyfind(declared, token, 0) == nil,
                 "#{token} is theme-invariant and must not appear in the #{place} block"
        end
      end
    end

    test "the stylesheet ships no @font-face rule; a comment that names it is not a rule", %{
      css: css
    } do
      refute font_face?(css)

      refute font_face?("/* a host opts in with its own @font-face */ .a { color: red }")
      assert font_face?("@font-face { font-family: X; src: url('/x.woff2'); }")
      assert font_face?("/* note */ @font-face { font-family: X; }")
    end

    test ".sg-admin-shell takes its family from the sans token, falling back to inheritance", %{
      css: css
    } do
      assert declares?(css, ".sg-admin-shell", "font-family", "var(--sg-font-sans, inherit)")

      planted = ".sg-admin-shell { font-family: var(--sg-font-sans); }"
      refute declares?(planted, ".sg-admin-shell", "font-family", "var(--sg-font-sans, inherit)")
    end

    test "controls inherit the shell family instead of falling back to the user agent face", %{
      css: css
    } do
      selector = ".sg-admin-shell :is(button, input, select, textarea)"

      assert declares?(css, selector, "font-family", "inherit")
      refute declares?(".sg-btn { font-family: inherit; }", selector, "font-family", "inherit")
    end

    test "one rule gives .sg-code and code in the shell the mono token, no ligatures and a slashed zero",
         %{css: css} do
      selectors = [".sg-code", ".sg-admin-shell code"]

      assert rule_bodies_all(css, selectors) != []
      assert declares?(css, selectors, "font-family", "var(--sg-font-mono)")
      assert declares?(css, selectors, "font-variant-ligatures", "none")
      assert declares?(css, selectors, "font-feature-settings", ~s("zero"))

      planted = ".sg-code { font-family: var(--sg-font-mono); }"
      refute declares?(planted, selectors, "font-family", "var(--sg-font-mono)")
      refute declares?(planted, ".sg-code", "font-feature-settings", ~s("zero"))
    end

    test "table cells use tabular numerals in both table families", %{css: css} do
      for selectors <- [
            [".sg-table td", ".sg-table th"],
            [".sg-table-panel td", ".sg-table-panel th"]
          ] do
        assert rule_bodies_all(css, selectors) != []
        assert declares?(css, selectors, "font-variant-numeric", "tabular-nums")
      end

      planted = ".sg-table td, .sg-table th { padding: 0; }"

      refute declares?(
               planted,
               [".sg-table td", ".sg-table th"],
               "font-variant-numeric",
               "tabular-nums"
             )
    end
  end

  # -- pure helpers --------------------------------------------------------------

  defp strip_comments(css), do: Regex.replace(~r{/\*.*?\*/}s, css, " ")

  defp collapse(text), do: text |> String.replace(~r/\s+/, " ") |> String.trim()

  # True when the comment-stripped text contains an @font-face at-rule.
  defp font_face?(css), do: css |> strip_comments() |> String.contains?("@font-face")

  # Declaration bodies of every rule whose selector list contains `selector` exactly.
  defp rule_bodies(css, selector) do
    for %{selectors: selectors, body: body} <- rules(css), selector in selectors, do: body
  end

  # Declaration bodies of every rule whose selector list contains every selector.
  defp rule_bodies_all(css, selectors) do
    for %{selectors: listed, body: body} <- rules(css),
        Enum.all?(List.wrap(selectors), &(&1 in listed)),
        do: body
  end

  # True when some rule listing every selector declares `property: value`.
  defp declares?(css, selectors, property, value) do
    css
    |> rule_bodies_all(selectors)
    |> Enum.any?(&({property, value} in declarations(&1)))
  end

  # `[{property, value}]` from a declaration body, whitespace-collapsed.
  defp declarations(body) do
    body
    |> String.split(";")
    |> Enum.flat_map(fn declaration ->
      case String.split(declaration, ":", parts: 2) do
        [property, value] -> [{collapse(property), collapse(value)}]
        _ -> []
      end
    end)
  end

  # A flat list of `%{selectors, body}`. Grouping at-rules (`@media`, `@layer`, ...)
  # are entered; any other block is a rule; `;` ends a statement at-rule.
  defp rules(css), do: css |> strip_comments() |> parse_rules([]) |> Enum.reverse()

  defp parse_rules(source, acc) do
    source = String.trim_leading(source)

    case :binary.match(source, ["{", ";"]) do
      :nomatch ->
        acc

      {position, 1} ->
        <<prelude::binary-size(position), delimiter::binary-size(1), rest::binary>> = source
        parse_after(delimiter, collapse(prelude), rest, acc)
    end
  end

  defp parse_after(";", _prelude, rest, acc), do: parse_rules(rest, acc)

  defp parse_after("{", prelude, rest, acc) do
    close = closing_brace(rest, 0, 1)
    body = binary_part(rest, 0, close)
    remainder = binary_part(rest, close + 1, byte_size(rest) - close - 1)

    acc =
      if String.starts_with?(prelude, @grouping_at_rules) do
        parse_rules(body, acc)
      else
        [%{selectors: split_selectors(prelude), body: body} | acc]
      end

    parse_rules(remainder, acc)
  end

  defp closing_brace(source, position, _depth) when position >= byte_size(source) do
    raise ArgumentError, "Could not find a balanced CSS block"
  end

  defp closing_brace(source, position, depth) do
    case :binary.at(source, position) do
      ?{ -> closing_brace(source, position + 1, depth + 1)
      ?} when depth == 1 -> position
      ?} -> closing_brace(source, position + 1, depth - 1)
      _other -> closing_brace(source, position + 1, depth)
    end
  end

  # Selectors split on top-level commas: a comma inside `(...)` or `[...]` stays.
  defp split_selectors(prelude) do
    prelude
    |> split_top_level(0, "", [])
    |> Enum.map(&collapse/1)
    |> Enum.reject(&(&1 == ""))
  end

  defp split_top_level("", _depth, current, acc), do: Enum.reverse([current | acc])

  defp split_top_level(<<?,, rest::binary>>, 0, current, acc),
    do: split_top_level(rest, 0, "", [current | acc])

  defp split_top_level(<<char, rest::binary>>, depth, current, acc) do
    depth =
      cond do
        char in [?(, ?[] -> depth + 1
        char in [?), ?]] -> max(depth - 1, 0)
        true -> depth
      end

    split_top_level(rest, depth, current <> <<char>>, acc)
  end
end

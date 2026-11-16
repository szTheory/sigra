defmodule Sigra.Brand.ContrastPairsTest do
  @moduledoc """
  BTOK-02: contrast proven over the IMPLEMENTED admin stylesheet, not over the book.

  `brand/brand.json` records 15 contrast pairs, each for light and dark (30 in all).
  Each one is bound below to the stylesheet token (or, for the two shape pairs, the
  shipped artwork) that is meant to deliver it. The test resolves that token through
  `Sigra.Test.Brand.CssContrast` (a cascade, not a flat merge) and asserts three
  things per pair: the colours the stylesheet really resolves to equal the book's
  recorded hexes, the ratio computed by `Sigra.Branding.Contrast.contrast_ratio/2`
  is within 0.01 of the recorded one, and it meets the book's minimum.

  A theme can be shown in two ways, and a missing declaration in the explicit
  blocks only shows in one of them, so every pair is evaluated in both:

    * light: the OS is light and no theme is chosen, or the OS is dark and the admin
      is set to Light;
    * dark: the OS is dark and no theme is chosen, or the OS is light and the admin
      is set to Dark.

  The instrument has to be seen to fire, so a planted bad colour (white on Kiln
  Bright, 2.48:1) and a planted missing explicit-block declaration are asserted to
  fail, and the thinnest margins are printed and asserted to lead with the known
  thinnest pair (`selected-status`, light), so an empty or no-op run cannot pass.
  """

  use ExUnit.Case, async: true

  alias Sigra.Test.Brand.CssContrast

  @root Path.expand("../../..", __DIR__)
  @brand_json Path.join(@root, "brand/brand.json")
  @admin_dir Path.join(@root, "priv/templates/sigra.install/admin")
  @logos %{
    light: Path.join(@admin_dir, "sigra-logo-primary.svg"),
    dark: Path.join(@admin_dir, "sigra-logo-primary-dark.svg")
  }
  @themes [:light, :dark]

  @external_resource @brand_json

  # Each book pair id bound to what delivers it in the stylesheet: the text (or shape)
  # source and the ground token. `{:ring, token}` is the OUTER layer of a box-shadow
  # token; `{:logo_square, theme}` is the square fill read from the shipped logo.
  # The bindings come from the UI-SPEC Contrast Contract table.
  @pair_bindings %{
    "body" => {{:token, "--sg-color-ink"}, "--sg-color-subtle"},
    "descriptor" => {{:token, "--sg-color-muted"}, "--sg-color-subtle"},
    "caption" => {{:token, "--sg-color-muted"}, "--sg-color-panel"},
    "application-copy" => {{:token, "--sg-color-ink"}, "--sg-color-panel"},
    "link" => {{:token, "--sg-color-brand-strong"}, "--sg-color-panel"},
    "focus" => {{:ring, "--sg-focus-ring"}, "--sg-color-subtle"},
    "artwork" => {:logo_square, "--sg-color-subtle"},
    "button" => {{:token, "--sg-color-on-brand"}, "--sg-color-brand"},
    "selected-row" => {{:token, "--sg-color-muted"}, "--sg-color-selected"},
    "selected-status" => {{:token, "--sg-status-unconfirmed"}, "--sg-color-selected"},
    "status-active" => {{:token, "--sg-status-active"}, "--sg-color-panel"},
    "status-unconfirmed" => {{:token, "--sg-status-unconfirmed"}, "--sg-color-panel"},
    "status-locked" => {{:token, "--sg-status-locked"}, "--sg-color-panel"},
    "status-suspended" => {{:token, "--sg-status-suspended"}, "--sg-color-panel"},
    "status-deleting" => {{:token, "--sg-status-deleting"}, "--sg-color-panel"}
  }
  @pair_ids @pair_bindings |> Map.keys() |> Enum.sort()

  setup_all do
    css = CssContrast.read_css()
    blocks = CssContrast.blocks(css)
    book = load_book()

    %{css: css, blocks: blocks, book: book, evaluations: evaluate_book(blocks, book)}
  end

  describe "the book and the bindings" do
    test "brand.json records 15 pair ids, each with light and dark text, ground and contrast",
         %{book: book} do
      assert map_size(book) == 15
      assert book |> Map.keys() |> Enum.sort() == @pair_ids

      for {id, pair} <- book, theme <- ["light", "dark"] do
        side = Map.fetch!(pair, theme)

        assert is_binary(side["text"]) and is_binary(side["ground"]),
               "#{id} #{theme}: text and ground must be hex strings"

        assert is_number(side["contrast"]), "#{id} #{theme}: contrast must be a number"
        assert is_number(pair["minimum"]), "#{id}: minimum must be a number"
      end
    end

    test "every pair is evaluated in both scopes of both themes (60 evaluations)", %{
      evaluations: evaluations
    } do
      assert length(evaluations) == 60

      for id <- @pair_ids, theme <- @themes do
        assert length(rows_for(evaluations, id, theme)) == 2,
               "#{id} #{theme} must be evaluated in exactly two scopes"
      end
    end

    test "the scopes of a theme are the two ways it can be shown" do
      assert CssContrast.scopes(:light) == [[os: :light, shell: nil], [os: :dark, shell: :light]]
      assert CssContrast.scopes(:dark) == [[os: :dark, shell: nil], [os: :light, shell: :dark]]
    end
  end

  describe "the 30 book pairs: hex parity with the book" do
    for id <- @pair_ids, theme <- @themes do
      test "#{id} #{theme}: text and ground resolve to the book's hexes in both scopes", %{
        evaluations: evaluations,
        book: book
      } do
        rows = rows_for(evaluations, unquote(id), unquote(theme))
        side = book_side(book, unquote(id), unquote(theme))

        assert length(rows) == 2
        Enum.each(rows, &assert_hex_parity!(&1, side))
      end
    end
  end

  describe "the 30 book pairs: ratio parity with the book and the minimum" do
    for id <- @pair_ids, theme <- @themes do
      test "#{id} #{theme}: ratio is within 0.01 of the recorded one and meets the minimum", %{
        evaluations: evaluations,
        book: book
      } do
        rows = rows_for(evaluations, unquote(id), unquote(theme))
        side = book_side(book, unquote(id), unquote(theme))

        assert length(rows) == 2
        Enum.each(rows, &assert_ratio!(&1, side))
      end
    end
  end

  describe "focus: the outer layer of --sg-focus-ring" do
    for {theme, expected} <- [light: "#9A3412", dark: "#F08A55"] do
      test "#{theme}: the outer ring layer is #{expected} and is at least 3:1 on the page", %{
        blocks: blocks
      } do
        for scope <- CssContrast.scopes(unquote(theme)) do
          computed = CssContrast.computed(blocks, scope)
          layers = CssContrast.shadow_colors(computed["--sg-focus-ring"])
          where = "focus #{unquote(theme)} (#{CssContrast.scope_label(scope)})"

          assert length(layers) == 2,
                 "#{where}: the ring must be two layers (a page-ground gap, then the ring)"

          ground = opaque_hex("--sg-color-subtle", computed)
          assert opaque_hex(hd(layers), computed) == ground, "#{where}: the gap layer is the page"

          outer = layers |> List.last() |> opaque_hex(computed)
          assert outer == unquote(expected), "#{where}: outer layer is #{inspect(outer)}"
          assert CssContrast.ratio(outer, ground) >= 3.0, "#{where}: ring below 3:1 on the page"
        end
      end
    end
  end

  describe "artwork: the logo square" do
    for {theme, expected_fills} <- [
          light: ["#1F1A17", "#C2410C"],
          dark: ["#F3EEE8", "#F08A55"]
        ] do
      test "#{theme}: the shipped logo fills are #{inspect(expected_fills)} and the square is at least 3:1 on the page",
           %{blocks: blocks, book: book} do
        fills = unquote(theme) |> logo_svg() |> CssContrast.svg_fills()
        assert fills == unquote(expected_fills)

        [_letters, square] = fills
        recorded = book_side(book, "artwork", unquote(theme))["contrast"]

        for scope <- CssContrast.scopes(unquote(theme)) do
          computed = CssContrast.computed(blocks, scope)
          ground = opaque_hex("--sg-color-subtle", computed)
          ratio = CssContrast.ratio(square, ground)
          where = "artwork #{unquote(theme)} (#{CssContrast.scope_label(scope)})"

          assert ratio >= 3.0, "#{where}: #{ratio}"
          assert_in_delta ratio, recorded, 0.01, "#{where}: book records #{recorded}"
        end
      end
    end
  end

  describe "planted controls: the instrument can go red" do
    test "a planted white label on Kiln Bright fails the pair check and the failure names the pair",
         %{blocks: blocks, book: book} do
      assert %{pass?: false, id: "button"} =
               CssContrast.check_pair("button", :dark, "#FFFFFF", "#F08A55")

      planted = %{"button" => {{:literal, "#FFFFFF"}, "--sg-color-brand"}}
      [row | _] = evaluate_book(blocks, book, planted) |> Enum.filter(&(&1.theme == :dark))
      side = book_side(book, "button", :dark)

      assert row.pass? == false
      assert_in_delta row.ratio, 2.48, 0.01

      error = assert_raise ExUnit.AssertionError, fn -> assert_ratio!(row, side) end
      assert error.message =~ "button dark"

      error = assert_raise ExUnit.AssertionError, fn -> assert_hex_parity!(row, side) end
      assert error.message =~ "button dark"
    end

    test "dropping the explicit-Light restatement of the Kiln pair is caught under a dark OS",
         %{blocks: blocks, book: book} do
      restated = ["--sg-color-brand", "--sg-color-on-brand"]

      for token <- restated do
        assert Enum.any?(blocks.explicit_light, &(elem(&1, 0) == token)),
               "#{token} must be declared in the explicit Light block for this control to mean anything"
      end

      broken =
        Map.update!(blocks, :explicit_light, fn declarations ->
          Enum.reject(declarations, &(elem(&1, 0) in restated))
        end)

      rows =
        broken
        |> evaluate_book(book)
        |> rows_for("button", :light)

      side = book_side(book, "button", :light)
      dark_os = Enum.find(rows, &(&1.scope == [os: :dark, shell: :light]))

      assert dark_os.text == "#17120F"

      assert_raise ExUnit.AssertionError, ~r/button light/, fn ->
        assert_hex_parity!(dark_os, side)
      end
    end
  end

  describe "the thinnest-margin printout" do
    test "lists evaluations by margin, ascending, and leads with selected-status light", %{
      evaluations: evaluations
    } do
      report = CssContrast.report(evaluations)
      lines = String.split(report, "\n")

      IO.puts("\nThinnest contrast margins, book pairs (id theme scope ratio minimum margin):")
      IO.puts(report)

      assert length(lines) == 60
      assert Enum.any?(Enum.take(lines, 3), &(&1 =~ "selected-status"))
      assert hd(lines) =~ ~r/^selected-status\s+light\s/
      assert report =~ "selected-status"

      margins = for line <- lines, do: line |> margin_of() |> String.to_float()
      assert margins == Enum.sort(margins)
    end
  end

  describe "helper additions" do
    test "shadow_colors/1 returns the colour of each layer in order" do
      assert CssContrast.shadow_colors("0 0 0 2px #F7F3EE, 0 0 0 calc(2px + 2px) #9a3412") ==
               ["#F7F3EE", "#9a3412"]

      assert CssContrast.shadow_colors(
               "inset 0 0 0 1px rgba(21, 21, 21, 0.1), 0 1px 2px rgb(0 0 0 / 5%)"
             ) == ["rgba(21, 21, 21, 0.1)", "rgb(0 0 0 / 5%)"]

      assert CssContrast.shadow_colors("0 0 0 3px color-mix(in oklab, #C2410C 35%, transparent)") ==
               ["color-mix(in oklab, #C2410C 35%, transparent)"]
    end

    test "shadow_colors/1 splits on top-level commas only and skips a layer with no colour" do
      assert CssContrast.shadow_colors("0 0 0 1px rgba(1, 2, 3, 0.5), 0 0 4px 0") ==
               ["rgba(1, 2, 3, 0.5)"]

      assert CssContrast.shadow_colors("") == []
      assert CssContrast.shadow_colors("none") == []
    end

    test "svg_fills/1 returns the distinct fill colours in order of appearance, upper-cased" do
      svg =
        ~s(<svg><path fill="#1f1a17" d="M0 0"/><path fill="#C2410C" d="M1 1"/>) <>
          ~s(<path fill='#1F1A17' d="M2 2"/></svg>)

      assert CssContrast.svg_fills(svg) == ["#1F1A17", "#C2410C"]
      assert CssContrast.svg_fills("<svg></svg>") == []
      assert CssContrast.svg_fills(~s(<path fill="none"/>)) == []
    end

    test "report/1 sorts by margin ascending, excludes exempt rows and can show only them" do
      wide = %{
        id: "wide",
        theme: :light,
        scope: [os: :light, shell: nil],
        ratio: 12.0,
        minimum: 4.5
      }

      thin = %{id: "thin", theme: :dark, scope: [os: :dark, shell: nil], ratio: 4.6, minimum: 4.5}

      exempt =
        %{id: "low", theme: :light, scope: [os: :light, shell: nil], ratio: 2.2, minimum: 4.5}
        |> Map.put(:exempt, "inactive component")

      lines = [wide, exempt, thin] |> CssContrast.report() |> String.split("\n")

      assert length(lines) == 2
      assert hd(lines) =~ ~r/^thin\s+dark\s/
      refute Enum.any?(lines, &(&1 =~ "low"))

      assert [only] =
               [wide, exempt, thin] |> CssContrast.report(exempt: :only) |> String.split("\n")

      assert only =~ "low"
      assert only =~ "exempt: inactive component"

      assert [wide, exempt, thin]
             |> CssContrast.report(exempt: :include)
             |> String.split("\n")
             |> length() == 3
    end

    test "report/1 refuses a row that was never evaluated" do
      row = %{id: "x", theme: :light, scope: [os: :light, shell: nil], ratio: nil, minimum: 4.5}

      assert_raise ArgumentError, ~r/never evaluated|unevaluated/, fn ->
        CssContrast.report([row])
      end
    end

    test "scope_label/1 names the OS and the chosen theme" do
      assert CssContrast.scope_label(os: :dark, shell: :light) == "os=dark shell=light"
      assert CssContrast.scope_label(os: :light, shell: nil) == "os=light shell=none"
    end
  end

  # -- evaluation ----------------------------------------------------------------

  defp load_book do
    @brand_json
    |> File.read!()
    |> JSON.decode!()
    |> get_in(["color", "contrastPairs"])
    |> Map.new(&{&1["id"], &1})
  end

  defp book_side(book, id, theme), do: book |> Map.fetch!(id) |> Map.fetch!(Atom.to_string(theme))

  defp evaluate_book(blocks, book, bindings \\ @pair_bindings) do
    for theme <- @themes, scope <- CssContrast.scopes(theme), {id, binding} <- bindings do
      evaluate_pair(blocks, book, id, binding, theme, scope)
    end
  end

  defp evaluate_pair(blocks, book, id, {text_source, ground_token}, theme, scope) do
    computed = CssContrast.computed(blocks, scope)
    minimum = book |> Map.fetch!(id) |> Map.fetch!("minimum")
    text = resolve_text(text_source, computed, theme)
    ground = opaque_hex(ground_token, computed)

    row = %{
      id: id,
      theme: theme,
      scope: scope,
      text: text,
      ground: ground,
      minimum: minimum,
      ratio: nil,
      pass?: false
    }

    if is_binary(text) and is_binary(ground) do
      %{ratio: ratio, pass?: pass?} = CssContrast.check_pair(id, theme, text, ground, minimum)
      %{row | ratio: ratio, pass?: pass?}
    else
      row
    end
  end

  defp resolve_text({:token, token}, computed, _theme), do: opaque_hex(token, computed)
  defp resolve_text({:literal, hex}, _computed, _theme), do: hex

  defp resolve_text({:ring, token}, computed, _theme) do
    case computed |> Map.fetch!(token) |> CssContrast.shadow_colors() do
      [] -> {:unresolved, "#{token} has no colour layer"}
      layers -> layers |> List.last() |> opaque_hex(computed)
    end
  end

  defp resolve_text(:logo_square, _computed, theme) do
    case theme |> logo_svg() |> CssContrast.svg_fills() do
      [_letters, square] -> square
      other -> {:unresolved, "the #{theme} logo has fills #{inspect(other)}, expected two"}
    end
  end

  defp logo_svg(theme), do: @logos |> Map.fetch!(theme) |> File.read!()

  # An opaque colour as upper-case hex. A translucent colour is refused rather than
  # silently composited, because a book pair is a colour on a colour.
  defp opaque_hex(expression, computed) do
    case CssContrast.resolve_color(expression, computed) do
      {:ok, {_r, _g, _b, alpha} = rgba} when alpha == 1 -> CssContrast.to_hex(rgba, "#FFFFFF")
      {:ok, {_r, _g, _b, alpha}} -> {:unresolved, "#{expression} is translucent (alpha #{alpha})"}
      {:unresolved, _reason} = unresolved -> unresolved
    end
  end

  defp rows_for(rows, id, theme), do: Enum.filter(rows, &(&1.id == id and &1.theme == theme))

  defp assert_hex_parity!(row, side) do
    where = where(row)

    assert row.text == String.upcase(side["text"]),
           "#{where}: text resolves to #{inspect(row.text)}, the book records #{side["text"]}"

    assert row.ground == String.upcase(side["ground"]),
           "#{where}: ground resolves to #{inspect(row.ground)}, the book records #{side["ground"]}"
  end

  defp assert_ratio!(row, side) do
    where = where(row)

    assert is_float(row.ratio),
           "#{where}: never evaluated (text #{inspect(row.text)} on #{inspect(row.ground)})"

    assert row.ratio >= row.minimum,
           "#{where}: #{row.ratio} is below the book minimum #{row.minimum}"

    assert_in_delta row.ratio,
                    side["contrast"],
                    0.01,
                    "#{where}: computed #{row.ratio}, the book records #{side["contrast"]}"
  end

  defp where(row), do: "#{row.id} #{row.theme} (#{CssContrast.scope_label(row.scope)})"

  defp margin_of(line) do
    [_whole, margin] = Regex.run(~r/margin=([+-]?\d+\.\d+)/, line)
    String.trim_leading(margin, "+")
  end
end

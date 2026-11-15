defmodule Sigra.Brand.CssContrastTest do
  @moduledoc """
  BTOK-02: the contrast instrument, proven on the CURRENT stylesheet before any
  token value changes.

  The tracer is one real path through every layer: parse the implemented admin
  stylesheet, resolve a token through the cascade (a `var()` resolves in the scope
  that declares it, a token a theme block does not restate resolves from `:root`),
  composite to hex, run `Sigra.Branding.Contrast.contrast_ratio/2`, assert. The
  body pair (`--sg-color-ink` on `--sg-color-subtle`) is the slice.

  A green run of a check proves nothing until the check has been seen to fire, so
  the positive control plants a bad colour (white label on `#F08A55`, 2.48:1) in
  memory and asserts the pair check goes red. Every real-file test asserts the
  parse is non-empty first, so a broken extraction cannot pass vacuously.
  """

  use ExUnit.Case, async: true

  alias Sigra.Branding.Contrast
  alias Sigra.Test.Brand.CssContrast

  @places [:root, :root_dark, :explicit_light, :explicit_dark]

  # In-memory stylesheet shaped like the shipped one: a :root block, a dark OS
  # block, and the two explicit shell blocks (inside a cascade layer). `--sg-a` is
  # an alias of a theme-variant token declared only in :root, the exact footgun
  # the four-place rule exists to prevent.
  @cascade_css """
  :root {
    --sg-x: #111111;
    --sg-a: var(--sg-x);
    --sg-chain: var(--sg-a);
    --sg-only-root: #abcdef;
    --sg-fallback: var(--sg-missing, #999999);
    --sg-dangling: var(--sg-missing);
    color-scheme: light;
  }

  @media (prefers-color-scheme: dark) {
    :root {
      --sg-x: #222222;
      color-scheme: dark;
    }
  }

  @layer sg-base {
    .sg-admin-shell[data-theme="light"],
    html[data-sg-admin-theme="light"] .sg-admin-shell {
      --sg-x: #333333;
    }

    .sg-admin-shell[data-theme="dark"],
    html[data-sg-admin-theme="dark"] .sg-admin-shell {
      --sg-x: #444444;
    }
  }
  """

  setup_all do
    css = CssContrast.read_css()
    %{css: css, blocks: CssContrast.blocks(css)}
  end

  describe "tracer: the body pair, end to end on the real stylesheet" do
    test "the four token places of the shipped stylesheet are parsed and non-empty", %{
      blocks: blocks
    } do
      for place <- @places do
        refute Map.fetch!(blocks, place) == [],
               "the #{place} block parsed to no --sg-* declarations; the extraction is broken"
      end
    end

    test "body pair (ink on subtle) is at least 4.5 in light", %{blocks: blocks} do
      computed = CssContrast.computed(blocks, os: :light, shell: nil)

      result = body_pair(computed, :light)

      assert result.id == "body"
      assert result.ratio >= 4.5, "body pair light is #{result.ratio}"
      assert result.pass?
    end

    test "body pair (ink on subtle) is at least 4.5 in dark", %{blocks: blocks} do
      computed = CssContrast.computed(blocks, os: :dark, shell: nil)

      result = body_pair(computed, :dark)

      assert result.ratio >= 4.5, "body pair dark is #{result.ratio}"
      assert result.pass?
    end

    test "the ratio is the one Sigra.Branding.Contrast.contrast_ratio/2 computes", %{
      blocks: blocks
    } do
      computed = CssContrast.computed(blocks, os: :light, shell: nil)

      result = body_pair(computed, :light)

      assert result.ratio == Contrast.contrast_ratio(result.text, result.ground)
      assert result.ratio == CssContrast.ratio(result.text, result.ground)
    end

    test "light and dark resolve to different pairs, so the scopes are not collapsed", %{
      blocks: blocks
    } do
      light = body_pair(CssContrast.computed(blocks, os: :light, shell: nil), :light)
      dark = body_pair(CssContrast.computed(blocks, os: :dark, shell: nil), :dark)

      refute light.text == dark.text
      refute light.ground == dark.ground
    end
  end

  describe "positive control: the pair check can go red" do
    test "a planted bad colour (white label on #F08A55, 2.48:1) fails the pair check" do
      result = CssContrast.check_pair("button-planted", :dark, "#FFFFFF", "#F08A55")

      assert result.id == "button-planted"
      assert result.pass? == false
      assert_in_delta result.ratio, 2.48, 0.01
    end

    test "a good pair passes and a custom minimum is honoured" do
      assert %{pass?: true, minimum: 4.5} =
               CssContrast.check_pair("ok", :light, "#000000", "#FFFFFF")

      assert %{pass?: true, minimum: 3} =
               CssContrast.check_pair("ring", :light, "#767676", "#FFFFFF", 3)

      assert %{pass?: false} = CssContrast.check_pair("ring", :light, "#767676", "#FFFFFF", 7)
    end
  end

  describe "computed/2 selects the scope the browser would" do
    test "os light and no shell: ink is the :root value", %{blocks: blocks} do
      computed = CssContrast.computed(blocks, os: :light, shell: nil)

      assert computed["--sg-color-ink"] == declared(blocks.root, "--sg-color-ink")
    end

    test "os dark and no shell: ink is the dark @media value", %{blocks: blocks} do
      computed = CssContrast.computed(blocks, os: :dark, shell: nil)

      assert computed["--sg-color-ink"] == declared(blocks.root_dark, "--sg-color-ink")
      refute computed["--sg-color-ink"] == declared(blocks.root, "--sg-color-ink")
    end

    test "os light and explicit dark shell: ink is the explicit-dark value", %{blocks: blocks} do
      computed = CssContrast.computed(blocks, os: :light, shell: :dark)

      assert computed["--sg-color-ink"] == declared(blocks.explicit_dark, "--sg-color-ink")
      refute computed["--sg-color-ink"] == declared(blocks.root, "--sg-color-ink")
    end

    test "os dark and explicit light shell: ink is the explicit-light value", %{blocks: blocks} do
      computed = CssContrast.computed(blocks, os: :dark, shell: :light)

      assert computed["--sg-color-ink"] == declared(blocks.explicit_light, "--sg-color-ink")
      refute computed["--sg-color-ink"] == declared(blocks.root_dark, "--sg-color-ink")
    end
  end

  describe "computed/2 mirrors the cascade, not a flat merge" do
    setup do
      %{planted: CssContrast.blocks(@cascade_css)}
    end

    test "an alias declared in :root stays at the :root value inside an explicit-dark shell", %{
      planted: planted
    } do
      computed = CssContrast.computed(planted, os: :light, shell: :dark)

      assert computed["--sg-x"] == "#444444"
      # The cascade footgun: the alias was substituted where it is declared (html),
      # so the shell inherits the light result even though --sg-x changed there.
      assert computed["--sg-a"] == "#111111"
      assert computed["--sg-chain"] == "#111111"
    end

    test "an alias resolves against the dark value at the root under a dark OS", %{
      planted: planted
    } do
      computed = CssContrast.computed(planted, os: :dark, shell: nil)

      assert computed["--sg-x"] == "#222222"
      assert computed["--sg-a"] == "#222222"
      assert computed["--sg-chain"] == "#222222"
    end

    test "an explicit light shell over a dark OS inherits the dark alias", %{planted: planted} do
      computed = CssContrast.computed(planted, os: :dark, shell: :light)

      assert computed["--sg-x"] == "#333333"
      assert computed["--sg-a"] == "#222222"
    end

    test "a token a theme block does not restate resolves from :root", %{planted: planted} do
      assert CssContrast.computed(planted, os: :light, shell: :dark)["--sg-only-root"] ==
               "#abcdef"

      assert CssContrast.computed(planted, os: :dark, shell: :light)["--sg-only-root"] ==
               "#abcdef"
    end

    test "a var() fallback is used for a missing token and an unfallbacked var stays visible", %{
      planted: planted
    } do
      computed = CssContrast.computed(planted, os: :light, shell: nil)

      assert computed["--sg-fallback"] == "#999999"
      assert computed["--sg-dangling"] == "var(--sg-missing)"
    end

    test "a self-referencing token does not loop" do
      blocks =
        CssContrast.blocks(
          ":root { --sg-loop: var(--sg-loop); --sg-b: var(--sg-c); --sg-c: var(--sg-b); }"
        )

      computed = CssContrast.computed(blocks, os: :light, shell: nil)

      assert computed["--sg-loop"] == "var(--sg-loop)"
      assert computed["--sg-b"] =~ "var("
    end

    test "invalid scope options are refused" do
      blocks = CssContrast.blocks(@cascade_css)

      assert_raise ArgumentError, fn -> CssContrast.computed(blocks, os: :auto, shell: nil) end

      assert_raise ArgumentError, fn ->
        CssContrast.computed(blocks, os: :light, shell: :system)
      end
    end
  end

  describe "resolve_color/2 colour shapes" do
    test "hex in three, six and eight digits" do
      assert {:ok, {170, 187, 204, 1.0}} = CssContrast.resolve_color("#abc")
      assert {:ok, {194, 65, 12, 1.0}} = CssContrast.resolve_color("#C2410C")
      assert {:ok, {194, 65, 12, alpha}} = CssContrast.resolve_color("#c2410c80")
      assert_in_delta alpha, 128 / 255, 0.0001
    end

    test "rgb and rgba in comma and slash forms" do
      assert {:ok, {21, 21, 21, 0.1}} = CssContrast.resolve_color("rgba(21, 21, 21, 0.1)")
      assert {:ok, {21, 21, 21, 0.16}} = CssContrast.resolve_color("rgb(21 21 21 / 0.16)")
      assert {:ok, {255, 255, 255, 1.0}} = CssContrast.resolve_color("rgb(255, 255, 255)")
      assert {:ok, {255, 255, 255, 0.5}} = CssContrast.resolve_color("rgb(255 255 255 / 50%)")
    end

    test "transparent is transparent black" do
      assert {:ok, {0, 0, 0, alpha}} = CssContrast.resolve_color("transparent")
      assert alpha == 0.0
    end

    test "a token name is looked up in the computed map; an unknown token is unresolved" do
      computed = %{"--sg-a" => "#112233", "--sg-b" => "var(--sg-a)"}

      assert {:ok, {17, 34, 51, 1.0}} = CssContrast.resolve_color("--sg-a", computed)
      assert {:ok, {17, 34, 51, 1.0}} = CssContrast.resolve_color("var(--sg-a)", computed)
      assert {:unresolved, reason} = CssContrast.resolve_color("--sg-nope", computed)
      assert reason =~ "--sg-nope"
    end

    test "resolve_hex/3 composites over a ground and returns upper-case hex" do
      assert {:ok, "#C2410C"} = CssContrast.resolve_hex("#c2410c")
      assert {:unresolved, _reason} = CssContrast.resolve_hex("oklch(0.7 0.1 40)")
    end
  end

  describe "extractors (consolidated for plan 261-03 to import)" do
    @planted_blocks """
    .alpha { --sg-b: 2px; --sg-a:   1px; }
    .mid { color: red; }
    .alpha { --sg-c: 3px; }
    @media (x) { .nested { --sg-n: 1; } }
    """

    test "extract_css_block/2 returns the first balanced block for a selector" do
      assert CssContrast.extract_css_block(@planted_blocks, ".alpha") ==
               "{ --sg-b: 2px; --sg-a:   1px; }"
    end

    test "extract_css_block/2 balances nested braces" do
      assert CssContrast.extract_css_block(@planted_blocks, "@media (x)") ==
               "{ .nested { --sg-n: 1; } }"
    end

    test "extract_css_block/2 raises ArgumentError for a missing selector" do
      assert_raise ArgumentError, ~r/\.absent/, fn ->
        CssContrast.extract_css_block(@planted_blocks, ".absent")
      end
    end

    test "extract_css_blocks/2 returns every block for a repeated selector" do
      assert CssContrast.extract_css_blocks(@planted_blocks, ".alpha") == [
               "{ --sg-b: 2px; --sg-a:   1px; }",
               "{ --sg-c: 3px; }"
             ]

      assert CssContrast.extract_css_blocks(@planted_blocks, ".absent") == []
    end

    test "take_balanced_block/1 raises ArgumentError on an unbalanced block" do
      assert_raise ArgumentError, fn -> CssContrast.take_balanced_block("{ .a { --sg-x: 1; }") end
    end

    test "extract_sg_declarations/1 returns sorted, whitespace-collapsed declarations" do
      block = CssContrast.extract_css_block(@planted_blocks, ".alpha")

      assert CssContrast.extract_sg_declarations(block) == ["--sg-a: 1px;", "--sg-b: 2px;"]
    end

    test "the :root block of the real stylesheet yields declarations", %{css: css} do
      declarations =
        css
        |> CssContrast.extract_css_block(":root")
        |> CssContrast.extract_sg_declarations()

      refute declarations == []
      assert Enum.any?(declarations, &(&1 =~ "--sg-color-ink:"))
    end

    test "css_path/0 is absolute and exists, whatever the working directory" do
      assert Path.type(CssContrast.css_path()) == :absolute
      assert File.regular?(CssContrast.css_path())
      assert String.ends_with?(CssContrast.css_path(), "admin/sigra_admin.css")
    end
  end

  defp body_pair(computed, theme) do
    {:ok, text} = CssContrast.resolve_hex("--sg-color-ink", computed)
    {:ok, ground} = CssContrast.resolve_hex("--sg-color-subtle", computed)

    CssContrast.check_pair("body", theme, text, ground)
  end

  defp declared(block, token) do
    {^token, value} = List.keyfind(block, token, 0)
    value
  end
end

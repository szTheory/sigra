defmodule Sigra.Test.Brand.CssContrast do
  @moduledoc """
  Test-only contrast instrument over the IMPLEMENTED admin stylesheet (BTOK-02).

  The brand book records 30 contrast pairs; this module is how a test evaluates
  them against what actually ships in
  `priv/templates/sigra.install/admin/sigra_admin.css`, not against the book.

  ## What it does

    * `blocks/1` parses the stylesheet into the four places a token lives: the light
      `:root` block, the `:root` block inside `@media (prefers-color-scheme: dark)`,
      and the explicit Light and Dark shell blocks. Each is an ordered list of
      `{"--sg-name", "raw value"}` with comments stripped and whitespace collapsed.
    * `computed/2` mirrors the cascade as two levels, not a flat merge. Level one is
      the root element (the `:root` declarations, then the dark `@media`
      declarations under a dark OS). Level two is the `.sg-admin-shell` element when
      an explicit theme is chosen: it inherits the level-one computed values and then
      applies its own block. A `var()` is substituted where it is declared, so an
      alias of a theme-variant token that is declared only in `:root` stays at the
      `:root` result inside an explicit-Dark shell. That is the footgun the
      four-place rule exists to prevent, and this is what lets a test catch it.
    * `resolve_color/2` turns a computed value into `{:ok, {r, g, b, a}}`, handling
      hex, `rgb()`/`rgba()`, `transparent`, and `color-mix()` in `srgb` and `oklab`.
      Anything else is `{:unresolved, reason}` so a caller fails closed rather than
      passing on an expression it could not evaluate.
    * `to_hex/2` composites an alpha colour over an opaque ground, and `check_pair/5`
      runs `Sigra.Branding.Contrast.contrast_ratio/2` (hex only, no alpha) on the
      result. `check_pair/5` is pure, so a test plants a bad colour in memory and
      watches it fail.

  The module also consolidates the block extractors that `admin_test.exs` keeps as
  private functions (`extract_css_block/2`, `extract_css_blocks/2`,
  `extract_sg_declarations/1`, `take_balanced_block/1`), so one parser remains. They
  raise `ArgumentError` where the private copies call `flunk`.

  Nothing here reads the environment, and the repo root comes from `__DIR__`, never
  the working directory.
  """

  alias Sigra.Branding.Contrast

  @typedoc "A parsed colour: channels in `0..255`, alpha in `0.0..1.0`."
  @type rgba :: {number(), number(), number(), float()}

  @typedoc "The four places a token is declared, each an ordered `{token, raw_value}` list."
  @type blocks :: %{
          root: [{String.t(), String.t()}],
          root_dark: [{String.t(), String.t()}],
          explicit_light: [{String.t(), String.t()}],
          explicit_dark: [{String.t(), String.t()}]
        }

  @root Path.expand("../../..", __DIR__)
  @admin_css "priv/templates/sigra.install/admin/sigra_admin.css"
  @dark_media "@media (prefers-color-scheme: dark)"
  @light_shell ~s(html[data-sg-admin-theme="light"] .sg-admin-shell)
  @dark_shell ~s(html[data-sg-admin-theme="dark"] .sg-admin-shell)
  @grouping_at_rules ["@media", "@layer", "@supports", "@container"]

  # -- files --------------------------------------------------------------------

  @doc "Absolute path of the shipped admin stylesheet, derived from this file's location."
  @spec css_path() :: Path.t()
  def css_path, do: Path.join(@root, @admin_css)

  @doc "The shipped admin stylesheet text."
  @spec read_css() :: String.t()
  def read_css, do: File.read!(css_path())

  # -- block extraction (consolidated from admin_test.exs) -----------------------

  @doc """
  The first balanced `{ ... }` block that follows `selector` in `css`, braces
  included. Raises `ArgumentError` when the selector or its block is missing.
  """
  @spec extract_css_block(String.t(), String.t()) :: String.t()
  def extract_css_block(css, selector) do
    case next_block(css, selector) do
      {:ok, block, _rest} -> block
      :nomatch -> raise ArgumentError, "Could not find CSS block for #{selector}"
    end
  end

  @doc """
  Every balanced block that follows an occurrence of `selector`, in source order.
  Returns `[]` when the selector does not occur.
  """
  @spec extract_css_blocks(String.t(), String.t()) :: [String.t()]
  def extract_css_blocks(css, selector), do: collect_blocks(css, selector, [])

  defp collect_blocks(css, selector, acc) do
    case next_block(css, selector) do
      {:ok, block, rest} -> collect_blocks(rest, selector, [block | acc])
      :nomatch -> Enum.reverse(acc)
    end
  end

  # The first block after `selector`, and the text after that block.
  defp next_block(css, selector) do
    with {selector_offset, _length} <- :binary.match(css, selector),
         {brace_offset, 1} <-
           :binary.match(css, "{", scope: {selector_offset, byte_size(css) - selector_offset}) do
      block =
        css
        |> binary_part(brace_offset, byte_size(css) - brace_offset)
        |> take_balanced_block()

      consumed = brace_offset + byte_size(block)
      {:ok, block, binary_part(css, consumed, byte_size(css) - consumed)}
    else
      :nomatch -> :nomatch
    end
  end

  @doc """
  The balanced `{ ... }` block at the start of `source`, braces included. Raises
  `ArgumentError` when the braces never balance.
  """
  @spec take_balanced_block(String.t()) :: String.t()
  def take_balanced_block(source) do
    close = closing_brace(source, 0, 0)
    binary_part(source, 0, close + 1)
  end

  # Offset of the `}` that brings `depth` back to zero.
  defp closing_brace(source, position, _depth) when position >= byte_size(source) do
    raise ArgumentError, "Could not find balanced CSS block"
  end

  defp closing_brace(source, position, depth) do
    case :binary.at(source, position) do
      ?{ -> closing_brace(source, position + 1, depth + 1)
      ?} when depth == 1 -> position
      ?} -> closing_brace(source, position + 1, depth - 1)
      _other -> closing_brace(source, position + 1, depth)
    end
  end

  @doc """
  The `--sg-name: value;` declarations of a block, whitespace-collapsed and sorted.
  """
  @spec extract_sg_declarations(String.t()) :: [String.t()]
  def extract_sg_declarations(block) do
    ~r/--sg-[\w-]+\s*:\s*[^;]+;/s
    |> Regex.scan(block)
    |> List.flatten()
    |> Enum.map(&collapse/1)
    |> Enum.sort()
  end

  # -- the four token places ----------------------------------------------------

  @doc """
  Parses `css` into the four token places (see the `t:blocks/0` type).

  Selectors are matched exactly (a selector list is split on commas), so a nested
  rule such as `html[data-sg-admin-theme="dark"] .sg-admin-shell .sg-x` is not
  mistaken for the shell block. A missing place is `[]`, never an error, so a
  caller must assert non-emptiness before trusting a result.
  """
  @spec blocks(String.t()) :: blocks()
  def blocks(css) do
    rules = css |> strip_comments() |> parse_rules([], []) |> Enum.reverse()

    %{
      root: declarations_for(rules, ":root", &(not media?(&1))),
      root_dark: declarations_for(rules, ":root", &dark_media?/1),
      explicit_light: declarations_for(rules, @light_shell, &(not media?(&1))),
      explicit_dark: declarations_for(rules, @dark_shell, &(not media?(&1)))
    }
  end

  defp declarations_for(rules, selector, context_filter) do
    rules
    |> Enum.filter(&(selector in &1.selectors and context_filter.(&1.context)))
    |> Enum.flat_map(&declarations(&1.body))
  end

  defp media?(context), do: Enum.any?(context, &String.starts_with?(&1, "@media"))
  defp dark_media?(context), do: @dark_media in context

  defp declarations(body) do
    ~r/(--sg-[\w-]+)\s*:\s*([^;]+?)\s*(?:;|\z)/s
    |> Regex.scan(body, capture: :all_but_first)
    |> Enum.map(fn [name, value] -> {name, collapse(value)} end)
  end

  defp strip_comments(css), do: Regex.replace(~r{/\*.*?\*/}s, css, " ")

  # A flat, reversed list of `%{selectors, body, context}`: grouping at-rules
  # (`@media`, `@layer`, ...) are entered and recorded in `context`, anything else
  # with a block is a rule.
  defp parse_rules(source, context, acc) do
    source = String.trim_leading(source)

    case :binary.match(source, ["{", ";"]) do
      :nomatch ->
        acc

      {position, 1} ->
        <<prelude::binary-size(position), delimiter::binary-size(1), rest::binary>> = source
        parse_after(delimiter, collapse(prelude), rest, context, acc)
    end
  end

  # `;` ends a statement at-rule such as `@layer a, b;`.
  defp parse_after(";", _prelude, rest, context, acc), do: parse_rules(rest, context, acc)

  defp parse_after("{", prelude, rest, context, acc) do
    close = closing_brace(rest, 0, 1)
    body = binary_part(rest, 0, close)
    remainder = binary_part(rest, close + 1, byte_size(rest) - close - 1)

    acc =
      if String.starts_with?(prelude, @grouping_at_rules) do
        parse_rules(body, context ++ [prelude], acc)
      else
        [%{selectors: split_selectors(prelude), body: body, context: context} | acc]
      end

    parse_rules(remainder, context, acc)
  end

  defp split_selectors(prelude) do
    prelude
    |> String.split(",")
    |> Enum.map(&collapse/1)
    |> Enum.reject(&(&1 == ""))
  end

  # -- cascade ------------------------------------------------------------------

  @doc """
  The computed value of every token for a scope.

  Options:

    * `:os` - `:light` (default) or `:dark`, the OS colour scheme.
    * `:shell` - `nil` (default, no admin shell: root element only), `:light` or
      `:dark`, the explicit admin theme on the shell element.

  Returns `%{"--sg-name" => computed_value}`. A `var()` with no declaration and no
  fallback stays in the value as written, so `resolve_color/2` reports it instead
  of the cascade silently inventing a colour.
  """
  @spec computed(blocks(), keyword()) :: %{String.t() => String.t()}
  def computed(blocks, opts \\ []) do
    os = Keyword.get(opts, :os, :light)
    shell = Keyword.get(opts, :shell)

    if os not in [:light, :dark] do
      raise ArgumentError, "expected :os to be :light or :dark, got: #{inspect(os)}"
    end

    if shell not in [nil, :light, :dark] do
      raise ArgumentError, "expected :shell to be nil, :light or :dark, got: #{inspect(shell)}"
    end

    root_level = compute_scope(root_declarations(blocks, os), %{})

    case shell do
      nil -> root_level
      theme -> Map.merge(root_level, compute_scope(shell_declarations(blocks, theme), root_level))
    end
  end

  defp root_declarations(blocks, :light), do: blocks.root
  defp root_declarations(blocks, :dark), do: blocks.root ++ blocks.root_dark

  defp shell_declarations(blocks, :light), do: blocks.explicit_light
  defp shell_declarations(blocks, :dark), do: blocks.explicit_dark

  # Later declarations win, as in the cascade.
  defp compute_scope(declarations, inherited) do
    raw = Map.new(declarations)
    Map.new(raw, fn {name, _value} -> {name, resolve_token(name, raw, inherited, [])} end)
  end

  defp resolve_token(name, raw, inherited, visiting) do
    visiting = [name | visiting]

    raw
    |> Map.fetch!(name)
    |> substitute(&lookup(&1, raw, inherited, visiting))
  end

  # A scope's own declarations win over what the element inherits. A reference back
  # into the chain being resolved is a cycle and is left unresolved.
  defp lookup(reference, raw, inherited, visiting) do
    cond do
      reference in visiting -> :error
      Map.has_key?(raw, reference) -> {:ok, resolve_token(reference, raw, inherited, visiting)}
      true -> Map.fetch(inherited, reference)
    end
  end

  # Replaces every `var(--name[, fallback])` in `value`. `lookup` returns
  # `{:ok, text}` or `:error`; with `:error` the fallback is used, or the `var()` is
  # left exactly as written.
  defp substitute(value, lookup), do: substitute_from(value, 0, lookup)

  defp substitute_from(value, from, lookup) do
    case :binary.match(value, "var(", scope: {from, byte_size(value) - from}) do
      :nomatch -> value
      {position, 4} -> substitute_at(value, position, lookup)
    end
  end

  defp substitute_at(value, position, lookup) do
    arguments_start = position + 4
    preceded_by_name? = position > 0 and name_byte?(:binary.at(value, position - 1))
    close = if preceded_by_name?, do: nil, else: closing_paren(value, arguments_start, 1)

    if is_nil(close) do
      substitute_from(value, arguments_start, lookup)
    else
      [name | fallback_parts] =
        value |> binary_part(arguments_start, close - arguments_start) |> split_top_level()

      replacement = var_replacement(name, fallback_parts, lookup)
      head = binary_part(value, 0, position)
      tail = binary_part(value, close + 1, byte_size(value) - close - 1)

      substitute_from(head <> replacement <> tail, position + byte_size(replacement), lookup)
    end
  end

  defp var_replacement(name, fallback_parts, lookup) do
    case {lookup.(name), fallback_parts} do
      {{:ok, text}, _fallback} -> text
      {:error, []} -> "var(#{name})"
      {:error, parts} -> parts |> Enum.join(",") |> String.trim() |> substitute(lookup)
    end
  end

  defp name_byte?(byte) when byte in ?a..?z or byte in ?A..?Z or byte in ?0..?9, do: true
  defp name_byte?(byte), do: byte in [?-, ?_]

  # Offset of the `)` that closes the call whose arguments start at `position`.
  defp closing_paren(value, position, _depth) when position >= byte_size(value), do: nil

  defp closing_paren(value, position, depth) do
    case :binary.at(value, position) do
      ?( -> closing_paren(value, position + 1, depth + 1)
      ?) when depth == 1 -> position
      ?) -> closing_paren(value, position + 1, depth - 1)
      _other -> closing_paren(value, position + 1, depth)
    end
  end

  # Splits on commas that are not inside parentheses; each part is trimmed.
  defp split_top_level(string) do
    {parts, current, _depth} =
      string
      |> :binary.bin_to_list()
      |> Enum.reduce({[], [], 0}, &split_byte/2)

    Enum.reverse([finish_part(current) | parts])
  end

  defp split_byte(?(, {parts, current, depth}), do: {parts, [?( | current], depth + 1}
  defp split_byte(?), {parts, current, depth}), do: {parts, [?) | current], depth - 1}
  defp split_byte(?,, {parts, current, 0}), do: {[finish_part(current) | parts], [], 0}
  defp split_byte(byte, {parts, current, depth}), do: {parts, [byte | current], depth}

  defp finish_part(reversed_bytes) do
    reversed_bytes |> Enum.reverse() |> :binary.list_to_bin() |> String.trim()
  end

  # -- colours ------------------------------------------------------------------

  @doc """
  Resolves a colour to `{:ok, {r, g, b, a}}`, or `{:unresolved, reason}`.

  `value` is a CSS colour expression or a `--sg-*` token name found in `computed`.
  Any `var()` in it is substituted from `computed` first.
  """
  @spec resolve_color(String.t(), %{String.t() => String.t()}) ::
          {:ok, rgba()} | {:unresolved, String.t()}
  def resolve_color(value, computed \\ %{}) do
    value = collapse(value)

    if String.starts_with?(value, "--") do
      resolve_token_name(value, computed)
    else
      value |> substitute(&Map.fetch(computed, &1)) |> parse_resolved()
    end
  end

  defp resolve_token_name(name, computed) do
    case Map.fetch(computed, name) do
      {:ok, value} -> resolve_color(value, computed)
      :error -> {:unresolved, "unknown token #{name}"}
    end
  end

  defp parse_resolved(value) do
    case Regex.run(~r/var\(\s*(--[\w-]+)/, value) do
      [_whole, name] -> {:unresolved, "undefined var(#{name}) with no fallback"}
      nil -> value |> String.downcase() |> parse_color()
    end
  end

  defp parse_color("transparent"), do: {:ok, {0, 0, 0, 0.0}}

  defp parse_color("currentcolor"),
    do: {:unresolved, "currentColor depends on the element, not on the token map"}

  defp parse_color("#" <> digits), do: parse_hex(digits)
  defp parse_color("rgb(" <> rest), do: parse_rgb(rest)
  defp parse_color("rgba(" <> rest), do: parse_rgb(rest)
  defp parse_color(other), do: {:unresolved, unsupported_reason(other)}

  defp unsupported_reason(value) do
    case Regex.run(~r/^([a-z][a-z0-9-]*)\(/, value) do
      [_whole, function] -> "unsupported function #{function}()"
      nil -> "unsupported colour value #{inspect(value)}"
    end
  end

  defp parse_hex(digits) do
    if String.match?(digits, ~r/\A(?:[0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})\z/) do
      <<r::binary-size(2), g::binary-size(2), b::binary-size(2), a::binary>> =
        digits |> expand_short_hex() |> Kernel.<>("ff") |> binary_part(0, 8)

      alpha = if byte_size(digits) in [4, 8], do: hex_byte(a) / 255, else: 1.0
      {:ok, {hex_byte(r), hex_byte(g), hex_byte(b), alpha}}
    else
      {:unresolved, "malformed hex colour #{inspect("#" <> digits)}"}
    end
  end

  defp expand_short_hex(digits) when byte_size(digits) in [3, 4] do
    digits |> String.graphemes() |> Enum.map_join(&(&1 <> &1))
  end

  defp expand_short_hex(digits), do: digits

  defp hex_byte(pair), do: pair |> Integer.parse(16) |> elem(0)

  defp parse_rgb(rest) do
    with {inner, ")"} <- String.split_at(rest, -1),
         tokens = inner |> String.replace(["/", ","], " ") |> String.split(),
         true <- length(tokens) in [3, 4],
         {:ok, [r, g, b | alpha]} <- parse_all(tokens, &parse_channel/2) do
      {:ok, {r, g, b, List.first(alpha, 1.0)}}
    else
      _other -> {:unresolved, "malformed rgb() colour #{inspect("rgb(" <> rest)}"}
    end
  end

  # Channels 0..255 (or percentages of 255); the optional fourth token is alpha.
  defp parse_all(tokens, parser) do
    tokens
    |> Enum.with_index()
    |> Enum.reduce_while({:ok, []}, fn {token, index}, {:ok, acc} ->
      case parser.(token, index) do
        {:ok, value} -> {:cont, {:ok, acc ++ [value]}}
        :error -> {:halt, :error}
      end
    end)
  end

  defp parse_channel(token, 3), do: parse_fraction(token)

  defp parse_channel(token, _index) do
    case parse_percentage_or_number(token, 255) do
      {:ok, value} -> {:ok, value |> clamp(0, 255) |> tidy()}
      :error -> :error
    end
  end

  defp parse_fraction(token) do
    case parse_percentage_or_number(token, 1) do
      {:ok, value} -> {:ok, clamp(value, 0, 1) * 1.0}
      :error -> :error
    end
  end

  # `scale` is what 100% means: 255 for a channel, 1 for an alpha.
  defp parse_percentage_or_number(token, scale) do
    case String.split_at(token, -1) do
      {number, "%"} -> with {:ok, value} <- parse_number(number), do: {:ok, value * scale / 100}
      _other -> parse_number(token)
    end
  end

  defp parse_number(string) do
    string = if String.starts_with?(string, "."), do: "0" <> string, else: string

    case Float.parse(string) do
      {number, ""} -> {:ok, number}
      _other -> :error
    end
  end

  # `21.0` reads better as `21`.
  defp tidy(number) when is_float(number) and number == trunc(number), do: trunc(number)
  defp tidy(number), do: number

  defp clamp(number, low, _high) when number < low, do: low
  defp clamp(number, _low, high) when number > high, do: high
  defp clamp(number, _low, _high), do: number

  # -- compositing and ratio ----------------------------------------------------

  @doc """
  Composites an `{r, g, b, a}` colour over an opaque ground hex and returns the
  resulting integer `{r, g, b}`. Channel arithmetic is in sRGB, as a browser blends,
  rounded half up. Alpha 0 returns the ground and alpha 1 returns the colour.
  """
  @spec composite(rgba(), String.t()) :: {0..255, 0..255, 0..255}
  def composite({r, g, b, alpha}, ground) do
    {gr, gg, gb} = Contrast.to_rgb(ground)

    {blend(r, gr, alpha), blend(g, gg, alpha), blend(b, gb, alpha)}
  end

  defp blend(channel, ground_channel, alpha) do
    mixed = channel * alpha + ground_channel * (1 - alpha)
    mixed |> clamp(0, 255) |> round_half_up()
  end

  defp round_half_up(number), do: trunc(number + 0.5)

  @doc """
  Composites an `{r, g, b, a}` colour over an opaque ground hex and returns
  upper-case `"#RRGGBB"`, the form `Sigra.Branding.Contrast.contrast_ratio/2` takes.
  """
  @spec to_hex(rgba(), String.t()) :: String.t()
  def to_hex(rgba, ground) do
    {r, g, b} = composite(rgba, ground)
    "#" <> hex_pair(r) <> hex_pair(g) <> hex_pair(b)
  end

  defp hex_pair(value), do: value |> Integer.to_string(16) |> String.pad_leading(2, "0")

  @doc """
  Resolves a colour or token (see `resolve_color/2`) and composites it over an
  opaque `ground` hex. `{:ok, "#RRGGBB"}` or `{:unresolved, reason}`.
  """
  @spec resolve_hex(String.t(), %{String.t() => String.t()}, String.t()) ::
          {:ok, String.t()} | {:unresolved, String.t()}
  def resolve_hex(value, computed \\ %{}, ground \\ "#FFFFFF") do
    with {:ok, rgba} <- resolve_color(value, computed), do: {:ok, to_hex(rgba, ground)}
  end

  @doc "WCAG 2.x contrast ratio of two opaque hex colours, from `Sigra.Branding.Contrast`."
  @spec ratio(String.t(), String.t()) :: float()
  def ratio(text, ground), do: Contrast.contrast_ratio(text, ground)

  @doc """
  Evaluates one contrast pair. Pure: a test can plant a colour in memory.

  Returns `%{id, theme, text, ground, ratio, minimum, pass?}`.
  """
  @spec check_pair(String.t(), atom(), String.t(), String.t(), number()) :: map()
  def check_pair(id, theme, text, ground, minimum \\ 4.5) do
    ratio = ratio(text, ground)

    %{
      id: id,
      theme: theme,
      text: text,
      ground: ground,
      ratio: ratio,
      minimum: minimum,
      pass?: ratio >= minimum
    }
  end

  # -- shared -------------------------------------------------------------------

  defp collapse(string), do: string |> String.replace(~r/\s+/, " ") |> String.trim()
end

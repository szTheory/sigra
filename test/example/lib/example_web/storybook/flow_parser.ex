defmodule ExampleWeb.Storybook.FlowParser do
  @moduledoc false

  # Parses the ```` ```flow ```` fenced blocks out of the admin persona-JTBD
  # rubric into flow maps. It is a separate module on purpose: an Elixir module
  # attribute cannot call a function defined in the same module, so `Flows` can
  # only read `@flows` from here if `parse!/2` lives somewhere else.
  #
  # The parser is a line-oriented state machine over the whole text, not a regex
  # over the file: the opening line number is the diagnostic for every failure,
  # and an unterminated block is an error rather than a silent no-match. Every
  # malformed shape raises `ArgumentError` naming the rubric path and, where
  # known, the block's opening line, so a broken authority document fails the
  # build instead of rendering an empty step list.

  @lenses [:platform_admin, :support_investigator, :org_admin]
  @required_keys ~w(id lens entry title)
  @flow_id ~r/^flow-[a-z0-9-]+$/
  @step_id ~r/^[a-z0-9]+(-[a-z0-9]+)*$/

  @doc """
  Parse every ```` ```flow ```` block in `text`, returning a map of flow-id atom
  (`:flow_support_investigator`) to `%{id, lens, entry, title, steps}`. `path`
  is the only source of the rubric name in error messages; the parser never
  reads a file itself, so it stays a pure function the contract test can drive
  with in-memory text.
  """
  @spec parse!(String.t(), String.t()) :: %{atom() => map()}
  def parse!(text, path) when is_binary(text) and is_binary(path) do
    blocks =
      text
      |> String.split("\n")
      |> Enum.with_index(1)
      |> collect_blocks(path, [], nil)

    if blocks == [] do
      raise ArgumentError, "no flow blocks found in #{path}"
    end

    blocks
    |> Enum.map(&build_flow!(&1, path))
    |> Enum.reduce(%{}, fn flow, acc ->
      key = flow_id_to_atom(flow.id)

      if Map.has_key?(acc, key) do
        raise ArgumentError,
              "duplicate flow id #{flow.id} at #{path}:#{flow.line}"
      end

      Map.put(acc, key, Map.delete(flow, :line))
    end)
  end

  # --- block collection -----------------------------------------------------

  @fence ~r/^(`{3,}|~{3,})(.*)$/

  defp collect_blocks([], path, _acc, {:flow, open_line, _lines}) do
    raise ArgumentError, "flow block opened at #{path}:#{open_line} is never closed"
  end

  defp collect_blocks([], _path, acc, _state), do: Enum.reverse(acc)

  defp collect_blocks([{line, number} | rest], path, acc, state) do
    trimmed = String.trim(line)

    fence =
      case Regex.run(@fence, trimmed, capture: :all_but_first) do
        [delimiter, info] -> {delimiter, String.trim(info)}
        nil -> nil
      end

    cond do
      state == nil and trimmed == "```flow" ->
        collect_blocks(rest, path, acc, {:flow, number, []})

      flow_candidate?(fence) ->
        raise ArgumentError, "malformed or nested flow opener at #{path}:#{number}"

      true ->
        collect_line(rest, path, acc, state, line, fence)
    end
  end

  defp flow_candidate?(nil), do: false
  defp flow_candidate?({_delimiter, info}), do: Regex.match?(~r/^flow(?:\s|$)/, info)

  defp collect_line(rest, path, acc, nil, _line, nil), do: collect_blocks(rest, path, acc, nil)

  defp collect_line(rest, path, acc, nil, _line, {delimiter, _info}) do
    collect_blocks(rest, path, acc, {:example, delimiter})
  end

  defp collect_line(rest, path, acc, {:example, opening} = state, _line, fence) do
    case fence do
      {closing, ""} ->
        if String.starts_with?(closing, opening) do
          collect_blocks(rest, path, acc, nil)
        else
          collect_blocks(rest, path, acc, state)
        end

      _ ->
        collect_blocks(rest, path, acc, state)
    end
  end

  defp collect_line(rest, path, acc, {:flow, open_line, lines}, _line, {"```", ""}) do
    block = %{line: open_line, lines: Enum.reverse(lines)}
    collect_blocks(rest, path, [block | acc], nil)
  end

  defp collect_line(rest, path, acc, {:flow, open_line, lines}, line, _fence) do
    collect_blocks(rest, path, acc, {:flow, open_line, [line | lines]})
  end

  # --- one block ------------------------------------------------------------

  defp build_flow!(%{line: open_line, lines: lines}, path) do
    {header_lines, step_lines} = split_at_blank(lines)

    headers = parse_headers(header_lines, open_line, path)

    Enum.each(@required_keys, fn key ->
      unless Map.has_key?(headers, key) do
        raise ArgumentError,
              "flow block at #{path}:#{open_line} is missing the #{key} key"
      end
    end)

    unknown = Map.keys(headers) -- @required_keys

    if unknown != [] do
      raise ArgumentError,
            "unknown flow key #{Enum.join(unknown, ", ")} at #{path}:#{open_line}"
    end

    id = Map.fetch!(headers, "id")

    unless Regex.match?(@flow_id, id) do
      raise ArgumentError,
            "flow id #{inspect(id)} at #{path}:#{open_line} must match flow-<slug>"
    end

    lens = parse_lens!(Map.fetch!(headers, "lens"), id, path, open_line)
    steps = Enum.map(step_lines, &parse_step!(&1, path, open_line))

    if steps == [] do
      raise ArgumentError, "flow #{id} at #{path}:#{open_line} has no steps"
    end

    validate_step_uniqueness!(steps, id, path, open_line)

    %{
      id: id,
      lens: lens,
      entry: Map.fetch!(headers, "entry"),
      title: Map.fetch!(headers, "title"),
      steps: steps,
      line: open_line
    }
  end

  # Headers come first, one `key: value` per line; a single blank line separates
  # them from the `step:` rows. Leading/trailing blank lines are tolerated so a
  # stray blank beside the fence is not a failure.
  defp split_at_blank(lines) do
    {header_lines, rest} = Enum.split_while(lines, &(String.trim(&1) != ""))
    step_lines = rest |> Enum.drop_while(&(String.trim(&1) == "")) |> drop_trailing_blanks()
    {header_lines, step_lines}
  end

  defp drop_trailing_blanks(lines) do
    lines |> Enum.reverse() |> Enum.drop_while(&(String.trim(&1) == "")) |> Enum.reverse()
  end

  defp parse_headers(lines, open_line, path) do
    Enum.reduce(lines, %{}, fn line, acc ->
      case String.split(line, ":", parts: 2) do
        [key, value] ->
          key = String.trim(key)
          value = String.trim(value)

          if Map.has_key?(acc, key) do
            raise ArgumentError,
                  "duplicate flow key #{key} at #{path}:#{open_line}"
          end

          # WR-01: a whitespace-only value is a missing value. Accepting it let a
          # `title:` with nothing after the colon render an empty heading.
          if value == "" do
            raise ArgumentError,
                  "flow key #{key} at #{path}:#{open_line} has an empty value"
          end

          Map.put(acc, key, value)

        [_] ->
          raise ArgumentError,
                "flow header line at #{path}:#{open_line} is not a `key: value` pair: #{inspect(line)}"
      end
    end)
  end

  defp parse_lens!(value, id, path, open_line) do
    case Enum.find(@lenses, &(Atom.to_string(&1) == value)) do
      nil ->
        raise ArgumentError,
              "flow #{id} at #{path}:#{open_line} has unknown lens #{inspect(value)}"

      lens ->
        lens
    end
  end

  defp parse_step!(line, path, open_line) do
    trimmed = String.trim(line)

    unless String.starts_with?(trimmed, "step:") do
      raise ArgumentError,
            "step row at #{path}:#{open_line} must start with `step:`: #{inspect(line)}"
    end

    rest = trimmed |> String.replace_prefix("step:", "") |> String.trim()
    fields = String.split(rest, "|", parts: 4)

    if length(fields) != 4 do
      raise ArgumentError,
            "step row at #{path}:#{open_line} has #{length(fields)} fields, expected 4: #{inspect(line)}"
    end

    [id, title, screen, instruction] = Enum.map(fields, &String.trim/1)

    if Enum.any?([id, title, screen, instruction], &(&1 == "")) do
      raise ArgumentError,
            "step row at #{path}:#{open_line} has an empty field: #{inspect(line)}"
    end

    # WR-02: `parts: 4` puts everything after the third separator into the
    # instruction, so a bare `|` (no surrounding spaces) survived the `" | "` check
    # and rendered verbatim. Any pipe in the instruction is a malformed row.
    if String.contains?(instruction, "|") do
      raise ArgumentError,
            "step instruction at #{path}:#{open_line} contains `|`: #{inspect(line)}"
    end

    unless Regex.match?(@step_id, id) do
      raise ArgumentError,
            "step id #{inspect(id)} at #{path}:#{open_line} must be a lowercase slug"
    end

    %{id: id, title: title, screen: screen, instruction: instruction}
  end

  defp validate_step_uniqueness!(steps, flow_id, path, open_line) do
    ids = Enum.map(steps, & &1.id)
    duplicates = ids -- Enum.uniq(ids)

    if duplicates != [] do
      raise ArgumentError,
            "flow #{flow_id} at #{path}:#{open_line} has duplicate step id #{inspect(hd(duplicates))}"
    end
  end

  defp flow_id_to_atom(id), do: id |> String.replace("-", "_") |> String.to_atom()
end

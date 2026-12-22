defmodule ExampleWeb.Storybook.Flows do
  @moduledoc false

  # The rubric is the single authority for the catalog's operator flows (FLOW-01).
  # The path is absolute: @external_resource resolves a relative path against this
  # project's mix.exs (test/example), not the repo root, so five `..` segments are
  # expanded from __DIR__ to reach the repo root.
  @rubric Path.expand("../../../../../guides/reference/admin-persona-jtbd-rubric.md", __DIR__)

  # Declared BEFORE the read below so the compiler records the dependency and
  # recompiles this module whenever the rubric changes. The rubric sits outside
  # test/example, so the dev code reloader does not watch it: after editing the
  # rubric, run `mix compile` in test/example (or restart the server). This
  # attribute covers `mix compile` and `mix test`, not live reload.
  @external_resource @rubric

  @flows @rubric |> File.read!() |> ExampleWeb.Storybook.FlowParser.parse!(@rubric)

  @doc "Every flow block in the rubric, keyed by flow-id atom."
  def flows, do: @flows

  @doc "The ordered steps of one flow, with `{placeholder}` tokens intact."
  def steps(flow_id), do: Map.fetch!(@flows, flow_id).steps

  @doc "The step ids of one flow, in order."
  def step_ids(flow_id), do: flow_id |> steps() |> Enum.map(& &1.id)

  @doc "The step titles of one flow, in order."
  def step_titles(flow_id), do: flow_id |> steps() |> Enum.map(& &1.title)

  @doc "The step instructions of one flow, in order, with `{placeholder}` tokens intact."
  def step_instructions(flow_id), do: flow_id |> steps() |> Enum.map(& &1.instruction)

  @doc "A one-line pointer naming the rubric section that owns this flow."
  def pointer(flow_id) do
    "Operator flow #{Map.fetch!(@flows, flow_id).id}: defined in " <>
      "guides/reference/admin-persona-jtbd-rubric.md under Operator Flows."
  end

  @doc """
  Substitute `{key}` tokens in `text` from `values`. Raises `ArgumentError` when
  any token survives, so a story cannot render a literal `{email}`.
  """
  def bind(text, values) when is_binary(text) and is_map(values) do
    bound =
      Enum.reduce(values, text, fn {key, value}, acc ->
        String.replace(acc, "{#{key}}", to_string(value))
      end)

    case Regex.run(~r/\{([^}]+)\}/, bound) do
      nil ->
        if String.contains?(bound, "{") do
          raise ArgumentError, "unbound flow token in #{inspect(bound)}"
        else
          bound
        end

      [token, key] ->
        raise ArgumentError, "unbound flow token #{token} (no #{key} value) in #{inspect(text)}"
    end
  end
end

defmodule ExampleWeb.Storybook.Select do
  @moduledoc false

  use PhoenixStorybook.Story, :component

  alias ExampleWeb.Storybook.PrimitiveFrame
  alias PhoenixStorybook.Stories.Variation
  alias Sigra.Admin.Components

  @impl true
  def function, do: &Components.filter_select/1

  @impl true
  def container, do: {:iframe, title: "Tasklane select preview"}

  @impl true
  def template, do: PrimitiveFrame.template()

  @impl true
  def variations do
    [
      %Variation{
        id: :outcome,
        description: "Default",
        attributes: %{
          label: "Outcome",
          name: "outcome",
          options: [{"Any", ""}, {"Success", "success"}, {"Failure", "failure"}]
        }
      },
      %Variation{
        id: :provider,
        description: "Selected value",
        attributes: %{
          label: "Provider",
          name: "provider",
          value: "github",
          options: [{"Any", ""}, {"GitHub", "github"}]
        }
      },
      %Variation{
        id: :empty,
        description: "No options available",
        attributes: %{
          label: "Organization",
          name: "organization",
          options: [{"No organizations available", ""}],
          disabled: true
        }
      },
      %Variation{
        id: :disabled,
        attributes: %{
          label: "Outcome",
          name: "outcome",
          value: "failure",
          options: [{"Any", ""}, {"Success", "success"}, {"Failure", "failure"}],
          disabled: true
        }
      },
      %Variation{
        id: :many_options,
        description: "Many options",
        attributes: %{
          label: "Organization",
          name: "organization",
          options: [
            {"Any", ""},
            {"Acme Corp", "acme"},
            {"Atlas Cold Storage · Bristol", "atlas-bristol"},
            {"Atlas Cold Storage · Leeds", "atlas-leeds"},
            {"Beta Labs", "beta"},
            {"Cairn Medical Logistics", "cairn"},
            {"Dorset Produce Cooperative", "dorset"},
            {"Eastport Freight Services", "eastport"},
            {"Fenwick Distribution", "fenwick"},
            {"Granite Bay Fulfilment", "granite-bay"},
            {"Harbourline Transport", "harbourline"},
            {"Isleway Grocers", "isleway"},
            {"Junction Rail Logistics", "junction"}
          ]
        }
      }
    ]
  end
end

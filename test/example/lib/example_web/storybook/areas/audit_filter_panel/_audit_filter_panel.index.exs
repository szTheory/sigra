defmodule ExampleWeb.Storybook.AuditFilterPanelIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Audit Filter Panel"
  def folder_index, do: 4

  def entry("initial"), do: [name: "Initial", index: 0]
  def entry("applied"), do: [name: "Actor, Outcome and Dates", index: 1]
  def entry("rejected_actor"), do: [name: "Actor Email Rejected", index: 2]
end

defmodule ExampleWeb.Storybook.UsersFilterPanelIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Users Filter Panel"
  def folder_index, do: 2

  def entry("initial"), do: [name: "Initial", index: 0]
  def entry("applied"), do: [name: "Several Filters Applied", index: 1]
  def entry("long_search"), do: [name: "Long Email Search", index: 2]
end

defmodule ExampleWeb.Storybook.PatternsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Patterns"
  def folder_index, do: 3
  def folder_open?, do: true
end

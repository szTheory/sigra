defmodule ExampleWeb.Storybook.ScreensIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Screens"
  def folder_index, do: 1
  def folder_open?, do: true

  def entry("user_audit"), do: [name: "User Audit"]
end

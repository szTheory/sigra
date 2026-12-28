defmodule ExampleWeb.Storybook.UserHealthIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "User Health"
  def folder_index, do: 1

  def entry("typical"), do: [name: "Tasklane Directory", index: 0]
  def entry("empty"), do: [name: "Empty Directory", index: 1]
  def entry("one_locked"), do: [name: "One Locked User", index: 2]
  def entry("large_directory"), do: [name: "Large Directory", index: 3]
end

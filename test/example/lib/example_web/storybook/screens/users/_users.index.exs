defmodule ExampleWeb.Storybook.UsersStatesIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Users"
  def entry("filtered_results"), do: [name: "Filtered Results", index: 0]
  def entry("no_matches"), do: [name: "No Matches", index: 1]
  def entry("dense_results"), do: [name: "Dense Results", index: 2]
  def entry("invalid_link"), do: [name: "Invalid Users Link", index: 3]
end

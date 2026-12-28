defmodule ExampleWeb.Storybook.UsersResultsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Users Results"
  def folder_index, do: 3

  def entry("dense"), do: [name: "Dense Results", index: 0]
  def entry("single_match"), do: [name: "One Match", index: 1]
  def entry("empty"), do: [name: "Empty Directory", index: 2]
  def entry("no_matches"), do: [name: "No Matches", index: 3]
  def entry("last_page"), do: [name: "Last Page · One Row", index: 4]
  def entry("rejected_request"), do: [name: "Request Rejected", index: 5]
end

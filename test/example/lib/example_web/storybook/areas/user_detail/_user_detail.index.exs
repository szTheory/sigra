defmodule ExampleWeb.Storybook.UserDetailIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Identity and Activity"

  def entry("user_detail"), do: [name: "Alice in Acme", index: 0]
  def entry("dave_locked"), do: [name: "Dave · Locked and Unconfirmed", index: 1]
  def entry("frank_scheduled"), do: [name: "Frank · Deletion Scheduled", index: 2]
  def entry("zoe_empty"), do: [name: "Zoe · Empty Detail", index: 3]
end

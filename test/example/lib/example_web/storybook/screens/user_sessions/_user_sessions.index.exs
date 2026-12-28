defmodule ExampleWeb.Storybook.UserSessionsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "User Sessions"

  def entry("sessions"), do: [name: "Active Sessions", index: 0]
  def entry("revoke_session_confirmation"), do: [name: "Revoke One Session", index: 1]
  def entry("revoke_all_confirmation"), do: [name: "Revoke All Sessions", index: 2]
  def entry("after_revocation"), do: [name: "After Revocation", index: 3]
  def entry(_story), do: []
end

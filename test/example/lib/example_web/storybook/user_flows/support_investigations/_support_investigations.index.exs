defmodule ExampleWeb.Storybook.SupportInvestigationsIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Support Investigation"
  def folder_open?, do: true

  def entry("sign_in_investigation"), do: [name: "Sign-in Investigation", index: 0]
  def entry("suspected_compromise"), do: [name: "Suspected Compromise", index: 1]
  def entry("blocked_sign_in"), do: [name: "Blocked Sign-in", index: 2]
  def entry("organization_access"), do: [name: "Organization Access", index: 3]
  def entry("reproduce_user_issue"), do: [name: "Reproduce a User Issue", index: 4]
  def entry("no_matching_account"), do: [name: "No Matching Account", index: 5]
  def entry("scheduled_deletion"), do: [name: "Scheduled Deletion", index: 6]
  def entry(_story), do: []
end

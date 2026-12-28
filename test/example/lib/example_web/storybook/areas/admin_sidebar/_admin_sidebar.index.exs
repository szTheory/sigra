defmodule ExampleWeb.Storybook.AdminSidebarIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Admin Sidebar"
  def folder_index, do: 1

  def entry("global"), do: [name: "Global Users", index: 0]
  def entry("organization"), do: [name: "Acme Audit", index: 1]
  def entry("org_admin"), do: [name: "Acme-only Admin", index: 2]
end

defmodule ExampleWeb.Storybook.AdminTopBarIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Admin Top Bar"
  def folder_index, do: 0

  def entry("global"), do: [name: "Global", index: 0]
  def entry("acme"), do: [name: "Acme Corp", index: 1]
  def entry("single"), do: [name: "One Organization", index: 2]
  def entry("empty"), do: [name: "No Organizations", index: 3]
  def entry("five"), do: [name: "Five Organizations", index: 4]
  def entry("six"), do: [name: "Six Organizations", index: 5]
  def entry("many"), do: [name: "Many Organizations", index: 6]
  def entry("recent"), do: [name: "Recent Organizations", index: 7]
  def entry("long_name"), do: [name: "Long Organization Name", index: 8]
  def entry("org_admin"), do: [name: "Org Admin Only", index: 9]
  def entry("outage"), do: [name: "Directory Unavailable", index: 10]
end

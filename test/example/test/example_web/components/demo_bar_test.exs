defmodule ExampleWeb.Components.DemoBarTest do
  use ExampleWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias ExampleWeb.Components.DemoBar

  describe "demo_bar/1 credential chip" do
    test "carries its email as the copy payload and keeps the click-to-copy hint" do
      persona = %{
        key: "alice",
        display_name: "Alice",
        email: "alice@demo.tasklane.test",
        password: "AliceDemoPass1!",
        feature: nil
      }

      html = render_component(&DemoBar.demo_bar/1, persona: persona, personas: [])

      assert html =~ ~s(data-copy="alice@demo.tasklane.test")
      assert html =~ ~s(title="Click to copy")
      # The visible text stays the email; the copy delegate never reads it.
      assert html =~ "alice@demo.tasklane.test"
    end
  end
end

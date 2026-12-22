defmodule StorybookFlowsContractTest do
  use ExUnit.Case, async: true

  alias ExampleWeb.Storybook.Flows

  @support_story Path.expand(
                   "../lib/example_web/storybook/user_flows/support_investigations/sign_in_investigation.story.exs",
                   __DIR__
                 )

  test "the sign-in investigation flow is defined in the rubric with ordered step ids" do
    assert Flows.step_ids(:flow_support_investigator) ==
             ~w(find-user account-detail audit return-search)
  end

  test "every step carries a non-empty title and screen" do
    for step <- Flows.steps(:flow_support_investigator) do
      assert is_binary(step.title) and step.title != ""
      assert is_binary(step.screen) and step.screen != ""
    end
  end

  test "the pointer is one line naming the rubric section" do
    pointer = Flows.pointer(:flow_support_investigator)

    assert length(String.split(pointer, "\n")) == 1
    assert pointer =~ "guides/reference/admin-persona-jtbd-rubric.md"
    assert pointer =~ "Operator Flows"
  end

  test "bind/2 substitutes a token and raises on a surviving one" do
    assert Flows.bind("Search for {email}.", %{email: "a@b"}) == "Search for a@b."

    assert_raise ArgumentError, fn ->
      Flows.bind("Search for {email}.", %{})
    end
  end

  test "the story derives its steps from Flows and restates none of the titles" do
    source = File.read!(@support_story)

    assert source =~ "Flows.steps(:flow_support_investigator)"

    for title <- Flows.step_titles(:flow_support_investigator) do
      refute source =~ title
    end
  end

  test "the curly-apostrophe instructions are pinned so the rendered copy cannot drift" do
    instructions = Flows.step_instructions(:flow_support_investigator)

    assert Enum.any?(instructions, &(&1 =~ "Alice’s last successful sign-in"))

    refute Enum.any?(instructions, &(&1 =~ "Alice's last successful sign-in"))
  end
end

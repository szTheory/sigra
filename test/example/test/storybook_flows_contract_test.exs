defmodule StorybookFlowsContractTest do
  use ExUnit.Case, async: true

  alias ExampleWeb.Storybook.{FlowParser, Flows}

  @story_dir "../lib/example_web/storybook/user_flows/support_investigations"
  @note_path Path.expand("../../../.planning/notes/sigra-support-investigation-flows.md", __DIR__)
  @rubric_path Path.expand("../../../guides/reference/admin-persona-jtbd-rubric.md", __DIR__)

  test "compilation rejects a mistyped second flow opener" do
    path = "fixture/rubric.md"
    good = flow_fixture("good")
    bad = String.replace_prefix(flow_fixture("bad"), "```flow", "```flow ignored")
    assert Map.keys(FlowParser.parse!(good, path)) == [:flow_good]

    module = StorybookFlowCompileFixture

    on_exit(fn ->
      :code.purge(module)
      :code.delete(module)
    end)

    quoted =
      quote do
        defmodule unquote(module) do
          @flows ExampleWeb.Storybook.FlowParser.parse!(
                   unquote(good <> "\n" <> bad),
                   unquote(path)
                 )
          def flows, do: @flows
        end
      end

    assert_raise ArgumentError, ~r/#{Regex.escape(path)}:9(?!\d)/, fn ->
      Code.compile_quoted(quoted)
    end
  end

  test "rejects a four-backtick flow after a valid block" do
    bad = String.replace_prefix(flow_fixture("bad"), "```flow", "````flow")
    assert_flow_error(flow_fixture("good") <> "\n" <> bad, 9)
  end

  test "rejects a flow inside a longer example even after a shorter closing fence" do
    for {example, line} <- [{"````markdown\n```", 11}, {"~~~~markdown\n~~~\n````", 12}] do
      text = Enum.join([flow_fixture("good"), example, flow_fixture("bad")], "\n")
      assert_flow_error(text, line)
    end
  end

  test "reports the inner opener and preserves the original line for an unclosed flow" do
    assert_flow_error("intro\n```flow\n" <> flow_fixture("bad"), 3)
    assert_flow_error("intro\n```flow\nid: flow-bad", 2)
  end

  test "ordinary fences preserve both valid flows and the rubric matches the compiled catalog" do
    first = flow_fixture("good")
    last = flow_fixture("next")
    path = "fixture/rubric.md"
    expected = FlowParser.parse!(first <> "\n" <> last, path)

    examples = [
      "```yaml\nid: flow-literal\n```",
      "````markdown\n```\nexample\n`````",
      "```\nliteral\n```",
      "~~~text\n```\n~~~"
    ]

    assert FlowParser.parse!(Enum.join([first | examples] ++ [last], "\n"), path) == expected
    assert FlowParser.parse!(File.read!(@rubric_path), @rubric_path) == Flows.flows()
  end

  defp assert_flow_error(text, line) do
    path = "fixture/rubric.md"

    assert_raise ArgumentError, ~r/#{Regex.escape(path)}:#{line}(?!\d)/, fn ->
      FlowParser.parse!(text, path)
    end
  end

  # Flow atom -> {story basename, kind}. Built flows render step titles; draft
  # flows render step instructions through FlowDraft.
  @stories %{
    flow_support_investigator: {"sign_in_investigation", :built},
    flow_suspected_compromise: {"suspected_compromise", :built},
    flow_blocked_sign_in: {"blocked_sign_in", :draft},
    flow_org_admin: {"organization_access", :draft},
    flow_reproduce_user_issue: {"reproduce_user_issue", :draft},
    flow_no_matching_account: {"no_matching_account", :draft},
    flow_scheduled_deletion: {"scheduled_deletion", :draft}
  }

  @step_ids %{
    flow_support_investigator: ~w(find-user account-detail audit return-search),
    flow_suspected_compromise:
      ~w(confirm-account compare-sign-ins review-sessions confirm-revocation verify-sessions),
    flow_blocked_sign_in: ~w(find-dave lockout-states attempts next-step),
    flow_org_admin: ~w(find-member membership audit-in-scope boundary),
    flow_reproduce_user_issue: ~w(confirm-issue verify reproduce end-impersonation audit-trail),
    flow_no_matching_account: ~w(search check-scope recover),
    flow_scheduled_deletion: ~w(find-frank scheduled-date next-step)
  }

  @draft_instructions %{
    flow_blocked_sign_in: [
      "Find Dave and confirm the account.",
      "Check the lockout and email confirmation states.",
      "Review the reported attempts against the audit history.",
      "Work out what Dave needs to do once the lockout ends."
    ],
    flow_org_admin: [
      "Start in Acme Corp and find Alice in Users.",
      "Check her membership and role.",
      "Review the audit history available within Acme.",
      "Check the permission boundary on a global link and identify what to hand off."
    ],
    flow_reproduce_user_issue: [
      "Confirm Alice’s account and the issue she reported.",
      "Verify your identity and start impersonation.",
      "Follow Alice’s steps while the impersonation indicator is visible.",
      "End impersonation and return to the investigation.",
      "Check that the audit history shows the start and end of the session."
    ],
    flow_no_matching_account: [
      "Search for the address Alice provided.",
      "Check the current organization, query, and active filters.",
      "Correct the search and confirm the recovered result."
    ],
    flow_scheduled_deletion: [
      "Find Frank and confirm the deletion state.",
      "Check whether the scheduled date and audit history answer his question.",
      "Identify the appropriate next step or handoff."
    ]
  }

  test "the rubric defines exactly the seven catalog flows" do
    assert Flows.flows()
           |> Map.values()
           |> Enum.map(& &1.id)
           |> Enum.sort() ==
             ~w(flow-support-investigator flow-suspected-compromise flow-blocked-sign-in flow-org-admin flow-reproduce-user-issue flow-no-matching-account flow-scheduled-deletion)
             |> Enum.sort()
  end

  test "each flow's step ids match the rubric's ordered list" do
    for {flow, ids} <- @step_ids do
      assert Flows.step_ids(flow) == ids, "unexpected step ids for #{flow}"
    end
  end

  test "every step carries a non-empty title and screen" do
    for {flow, _ids} <- @step_ids, step <- Flows.steps(flow) do
      assert is_binary(step.title) and step.title != "", "#{flow} step #{step.id} has no title"
      assert is_binary(step.screen) and step.screen != "", "#{flow} step #{step.id} has no screen"
    end
  end

  test "the pointer is one line naming the rubric section" do
    for {flow, _ids} <- @step_ids do
      pointer = Flows.pointer(flow)

      assert length(String.split(pointer, "\n")) == 1
      assert pointer =~ "guides/reference/admin-persona-jtbd-rubric.md"
      assert pointer =~ "Operator Flows"
    end
  end

  test "bind/2 substitutes a token and raises on a surviving one" do
    assert Flows.bind("Search for {email}.", %{email: "a@b"}) == "Search for a@b."

    assert_raise ArgumentError, fn ->
      Flows.bind("Search for {email}.", %{})
    end
  end

  test "built stories derive their steps from Flows and restate none of the titles" do
    for {flow, {name, :built}} <- @stories do
      source = read_story(name)

      assert source =~ "Flows.steps(:#{flow})", "#{name} does not call Flows.steps"

      for title <- Flows.step_titles(flow) do
        refute source =~ title, "#{name} restates the step title #{inspect(title)}"
      end
    end
  end

  test "draft stories derive their instructions from Flows and restate none of them" do
    for {flow, {name, :draft}} <- @stories do
      source = read_story(name)

      assert source =~ "Flows.step_instructions(:#{flow})",
             "#{name} does not call Flows.step_instructions"

      for instruction <- Flows.step_instructions(flow) do
        refute source =~ instruction, "#{name} restates the instruction #{inspect(instruction)}"
      end
    end
  end

  test "the draft flows' instructions are byte-stable" do
    for {flow, expected} <- @draft_instructions do
      assert Flows.step_instructions(flow) == expected, "instructions drifted for #{flow}"
    end
  end

  test "the curly-apostrophe instructions are pinned so the rendered copy cannot drift" do
    support = Flows.step_instructions(:flow_support_investigator)
    assert Enum.any?(support, &(&1 =~ "Alice’s last successful sign-in"))
    refute Enum.any?(support, &(&1 =~ "Alice's last successful sign-in"))

    reproduce = Flows.step_instructions(:flow_reproduce_user_issue)
    assert Enum.any?(reproduce, &(&1 =~ "Confirm Alice’s account and the issue she reported."))

    assert Enum.any?(
             reproduce,
             &(&1 =~ "Follow Alice’s steps while the impersonation indicator is visible.")
           )
  end

  test "the support-investigations index still lists seven entries" do
    index = File.read!(Path.expand("#{@story_dir}/_support_investigations.index.exs", __DIR__))
    assert length(Regex.scan(~r/def entry\("/, index)) == 7
  end

  test "the planning note points at the rubric and restates no step title" do
    note = File.read!(@note_path)
    assert note =~ "guides/reference/admin-persona-jtbd-rubric.md"

    for {flow, _ids} <- @step_ids, title <- Flows.step_titles(flow) do
      refute note =~ title, "the planning note restates #{inspect(title)} from #{flow}"
    end
  end

  test "the rubric carries no planning path and no home-path literal" do
    rubric = File.read!(@rubric_path)
    refute rubric =~ ".planning"
    refute rubric =~ "/Users/"
    refute rubric =~ "/home/"
  end

  defp read_story(name) do
    File.read!(Path.expand("#{@story_dir}/#{name}.story.exs", __DIR__))
  end

  defp flow_fixture(id) do
    "```flow\nid: flow-#{id}\nlens: platform_admin\nentry: Example\ntitle: Example\n\nstep: first | First | Screen | Instruction\n```"
  end
end

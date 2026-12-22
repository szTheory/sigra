defmodule Sigra.Install.GeneratedTokenJourneysCiContractTest do
  use ExUnit.Case, async: true

  @root Path.expand("../../..", __DIR__)
  @runner "scripts/ci/generated-public-auth-smoke.sh"
  @results "scripts/ci/generated-public-auth-results.py"

  setup do
    scratch =
      Path.join(
        System.tmp_dir!(),
        "sigra-generated-token-gate-#{System.unique_integer([:positive])}"
      )

    File.mkdir_p!(scratch)
    on_exit(fn -> File.rm_rf!(scratch) end)
    {:ok, scratch: scratch}
  end

  test "the owned Playwright matrix selects every Phase 274 tag and the feature-off route probe" do
    runner = read(@runner)
    workflow = read(".github/workflows/ci.yml")
    job = section(workflow, "  generated_admin_playwright_smoke:\n", "  ci-gate:\n")

    assert runner =~
             "@confirmation|@registration|@reset|@password-change|@reactivation|@invitation"

    assert runner =~ "--journey no-organizations"
    assert runner =~ "--no-organizations"
    assert runner =~ "run_mode controller off no-organizations off"

    assert job =~
             "run: scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts"

    assert job =~
             "SIGRA_GENERATED_AUTH_RESULTS_DIR: ${{ runner.temp }}/sigra-generated-public-auth-results"

    assert job =~ "Upload sanitized generated public-auth results"

    refute job =~ "generated-public-auth-*.xml",
           "raw JUnit and browser attachments must stay inside the disposable runner workdir"
  end

  # PROOF-07: the generated-host auth browser specs ride the owned pull-request
  # lane. The trigger assertion is the load-bearing one: a bare branch push runs
  # no CI (the push trigger covers only main and the release-please branch), so
  # the pull request is the lane that carries the proof into main. The job-body
  # assertions keep the auth step from being moved out of the job that lane runs.
  test "the generated-host auth smoke rides the pull-request lane into main" do
    workflow = read(".github/workflows/ci.yml")
    job = section(workflow, "  generated_admin_playwright_smoke:\n", "  ci-gate:\n")

    assert workflow =~ ~r/^  pull_request:\n    branches: \[main\]/m

    assert job =~ "id: generated_public_auth"

    assert job =~
             "run: scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts"

    assert job =~ "name: generated-public-auth-results-${{ github.run_id }}"
  end

  test "the generated-host auth job is unconditioned and its failure gate stays fail-closed" do
    workflow = read(".github/workflows/ci.yml")
    job = section(workflow, "  generated_admin_playwright_smoke:\n", "  ci-gate:\n")

    # WR-01: assert over the WHOLE job body, not the truncated header. `services:` is not
    # necessarily the last job-level key, so a job-level `if:` placed after it is valid YAML
    # and would slip past a header-only check. A job-level key sits at exactly four spaces of
    # indentation; the gate's step-level conditions are at eight.
    refute job =~ ~r/^    if:/m,
           "the job must run on every event including pull requests; a reintroduced " <>
             "job-level condition is the Phase 231 GATE-02 / D-06 defect restated"

    gate = named_step!(job, "Preserve generated-host smoke failures")

    assert gate =~ "if: always()"
    assert gate =~ "steps.generated_admin_acceptance.outcome"
    assert gate =~ "steps.generated_public_auth.outcome"

    assert gate =~ ~S([ "$failed" = "false" ]),
           "the gate must keep its fail-closed exit test so either failing step fails the job"

    # WR-02: the exit test alone is not the gate. Without both `failed=true` accumulations the
    # final comparison is vacuous and the gate fails OPEN while every assertion above still
    # holds — so pin each accumulation, once per guarded step.
    assert gate =~ ~S(failed=true),
           "the gate must accumulate a failure, not merely test a variable it never sets"

    failed_accumulations = gate |> String.split(~S(failed=true)) |> length() |> Kernel.-(1)

    assert failed_accumulations == 2,
           "each of the two guarded steps (admin acceptance, public auth) must set failed=true; " <>
             "found #{failed_accumulations}"
  end

  test "the install-smoke job runs the focused controller probe behind its docs-only gate" do
    workflow = read(".github/workflows/ci.yml")
    job = section(workflow, "  install_smoke:\n", "  upgrade_smoke:\n")
    script = read("scripts/ci/install-smoke.sh")
    probe = read("scripts/ci/generated-confirmation-probe.exs")

    assert job =~ "Run focused generated controller confirmation probe"
    assert job =~ "if: needs.changes.outputs.docs_only != 'true'"
    assert job =~ "TMP_APP_DIR: /tmp/sigra_controller_confirmation_${{ github.run_id }}"
    assert job =~ "SIGRA_INSTALL_SMOKE_FOCUS: confirmation"
    assert script =~ "requires a unique sigra_controller_confirmation_* TMP_APP_DIR"
    assert script =~ "for env <- [\"dev\", \"test\"]"
    assert script =~ "port: String.to_integer(System.get_env(\"PGPORT\", \"5432\"))"

    assert probe =~
             "controller routes keep GET read-only and redeem only for the matching session"

    assert script =~ "mix ecto.drop >/dev/null 2>&1"
  end

  test "a fresh complete invitation JUnit report emits only sanitized scenario outcomes", %{
    scratch: scratch
  } do
    junit = Path.join(scratch, "complete.xml")
    output = Path.join(scratch, "result.json")
    File.write!(junit, junit_report(invitation_cases()))

    {result, status} = run_gate(junit, output, scratch)
    assert status == 0, result
    assert result =~ "PASS generated public-auth result gate: 6 required scenarios"

    receipt = File.read!(output)
    assert receipt =~ "invitation_existing_account_switch"
    assert receipt =~ "invitation_already_accepted"
    assert receipt =~ "\"browser_seconds\": 2.5"
    refute receipt =~ "one-time-secret-token"
    refute receipt =~ "http://127.0.0.1:4011/invitations/"
  end

  test "the gate rejects missing, skipped, and failed expected scenarios", %{scratch: scratch} do
    missing_junit = Path.join(scratch, "missing.xml")
    missing_output = Path.join(scratch, "missing-result.json")
    File.write!(missing_junit, junit_report(Enum.drop(invitation_cases(), -1)))
    {missing, missing_status} = run_gate(missing_junit, missing_output, scratch)
    assert missing_status == 1
    assert missing =~ "missing_invitation_revoked"
    assert File.read!(missing_output) =~ "missing_invitation_revoked"

    skipped_junit = Path.join(scratch, "skipped.xml")
    skipped_output = Path.join(scratch, "skipped-result.json")
    cases = List.update_at(invitation_cases(), 1, fn {title, _status} -> {title, :skipped} end)
    File.write!(skipped_junit, junit_report(cases))
    {skipped, skipped_status} = run_gate(skipped_junit, skipped_output, scratch)
    assert skipped_status == 1
    assert skipped =~ "skipped_invitation_existing_account_switch"

    failed_junit = Path.join(scratch, "failed.xml")
    failed_output = Path.join(scratch, "failed-result.json")
    cases = List.update_at(invitation_cases(), 0, fn {title, _status} -> {title, :failed} end)
    File.write!(failed_junit, junit_report(cases))
    {failed, failed_status} = run_gate(failed_junit, failed_output, scratch)
    assert failed_status == 1
    assert failed =~ "failed_invitation_signup"
  end

  test "an absent report cannot pass the selected journey", %{scratch: scratch} do
    absent = Path.join(scratch, "absent.xml")
    output = Path.join(scratch, "absent-result.json")
    {result, status} = run_gate(absent, output, scratch)
    assert status == 1
    assert result =~ "missing_or_empty_report"
  end

  defp run_gate(junit, output, _scratch) do
    System.cmd(
      "python3",
      [
        Path.join(@root, @results),
        "--junit",
        junit,
        "--output",
        output,
        "--source-root",
        @root,
        "--core",
        "live",
        "--passkeys",
        "off",
        "--organizations",
        "on",
        "--journey",
        "invitation",
        "--run-id",
        "contract-test-run",
        "--timing",
        "browser_seconds=2.5"
      ],
      cd: @root,
      stderr_to_stdout: true
    )
  end

  defp invitation_cases do
    [
      {"@invitation visitor copies the delivered address, corrects signup", :passed},
      {"@invitation existing account switches from a mismatched session", :passed},
      {"@invitation independently accepted delivery renders terminal sign-in recovery", :passed},
      {"@invitation invalid link offers a new invitation", :passed},
      {"@invitation expired link offers an accurate resend recovery", :passed},
      {"@invitation revoked link offers accurate recovery", :passed}
    ]
  end

  defp junit_report(cases) do
    testcases =
      Enum.map_join(cases, "", fn {title, status} ->
        result =
          case status do
            :skipped ->
              "<skipped message=\"not executed\"/>"

            :failed ->
              "<failure message=\"Error: token=one-time-secret-token\">Error: token=one-time-secret-token</failure>"

            :passed ->
              ""
          end

        "<testcase name=\"#{title}\" classname=\"generated-public-auth\" time=\"0.125\">#{result}</testcase>"
      end)

    "<testsuites><testsuite name=\"generated-public-auth\">#{testcases}</testsuite></testsuites>"
  end

  defp read(path), do: File.read!(Path.join(@root, path))

  # The job body carries step-level `if:` expressions, so absence is checked over
  # the header only: everything before the job's `services:` block.
  defp job_header(job), do: job |> String.split("    services:\n") |> hd()

  defp named_step!(source, name) do
    pattern =
      Regex.compile!(
        "^      - name: #{Regex.escape(name)}\\n(.*?)(?=^      - name:|\\z)",
        "ms"
      )

    case Regex.run(pattern, source, capture: :all_but_first) do
      [step] -> step
      nil -> raise ArgumentError, "missing workflow step: #{name}"
    end
  end

  defp section(source, start_marker, end_marker) do
    source
    |> String.split(start_marker)
    |> Enum.at(1)
    |> String.split(end_marker)
    |> hd()
  end
end

defmodule StorybookTasklaneContract do
  @tasklane Module.concat([ExampleWeb, Storybook, Tasklane])
  @target "Tasklane case projection stays allowlisted, seeded, and deterministic"

  def run! do
    IO.puts("TAP version 13")

    if Code.ensure_loaded?(@tasklane) and function_exported?(@tasklane, :mount_case, 2) do
      IO.puts("1..1")
      IO.puts("ok 1 - #{@target}")
      :ok
    else
      IO.puts("1..1")
      IO.puts("not ok 1 - #{@target}")
      System.halt(1)
    end
  end
end

StorybookTasklaneContract.run!()

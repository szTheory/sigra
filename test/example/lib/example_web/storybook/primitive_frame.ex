if Application.compile_env(:example, :storybook_review, false) do
  defmodule ExampleWeb.Storybook.PrimitiveFrame do
    @moduledoc false

    def template(content \\ "<.psb-variation />") do
      """
      <link rel="stylesheet" href="/assets/sigra_admin.css" />
      <link rel="stylesheet" href="/assets/css/sigra_admin_brand.css" />
      <div class="sg-admin-shell sg-primitive-preview">
        <div class="sg-container sg-cluster sg-cluster--center">
          #{content}
        </div>
      </div>
      """
    end
  end
end

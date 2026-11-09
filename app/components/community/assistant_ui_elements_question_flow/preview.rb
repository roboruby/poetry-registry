# frozen_string_literal: true

module Community
  module AssistantUiElementsQuestionFlow
    class Preview < Poetry::Core::Preview::Base
      STEPS = [
        { id: "stack", question: "Which database should the new service use?", description: "Pick the one you want me to set up.",
          options: [
            { id: "postgres", label: "PostgreSQL", description: "Relational, strong consistency" },
            { id: "sqlite", label: "SQLite", description: "One file, no server" },
            { id: "dynamo", label: "DynamoDB", description: "Managed key-value", disabled: true }
          ] },
        { id: "extras", question: "What should I add while I am there?", description: "Pick up to two.",
          selection_mode: "multiple", min_selections: 1, max_selections: 2,
          options: [ { id: "tests", label: "Tests" }, { id: "ci", label: "A CI workflow" }, { id: "docs", label: "README section" } ] },
        { id: "deploy", question: "Deploy when it is done?",
          options: [ { id: "yes", label: "Yes, to staging" }, { id: "no", label: "No, leave it for me" } ] }
      ].freeze

      def open = render_component(id: "flow_1", steps: STEPS, complete_url: "/questions/flow1/answers", complete_label: "Start")

      def rejected
        render_component(id: "flow_2", steps: STEPS, default_value: { "stack" => [ "sqlite" ], "extras" => %w[tests ci] },
                         error: "I could not start the job. Try again.", complete_url: "/questions/flow1/answers")
      end

      def receipt = render_component(steps: STEPS, choice: { "stack" => [ "postgres" ], "extras" => %w[tests docs], "deploy" => [ "no" ] })

      def display = render_component(steps: STEPS.first(2))
    end
  end
end

# frozen_string_literal: true

module Community
  module AssistantUiElementsOptionList
    class Preview < Poetry::Core::Preview::Base
      DATABASES = [
        { id: "postgres", label: "PostgreSQL", description: "Relational, strong consistency, JSON columns" },
        { id: "sqlite", label: "SQLite", description: "One file, no server, great for a single node" },
        { id: "dynamo", label: "DynamoDB", description: "Managed key-value, pay per request", disabled: true }
      ].freeze

      STEPS = [
        { id: "tests", label: "Write the tests first" },
        { id: "types", label: "Add type signatures" },
        { id: "docs", label: "Update the README" },
        { id: "bench", label: "Run the benchmarks", description: "Takes about four minutes" }
      ].freeze

      def single = render_component(options: DATABASES, confirm_url: "/questions/q1/answer")

      def multiple
        render_component(options: STEPS, selection_mode: "multiple", default_value: [ "tests" ], max_selections: 2,
                         confirm_url: "/questions/q2/answer", confirm_label: "Apply")
      end

      def rejected
        render_component(options: DATABASES, confirm_url: "/questions/q1/answer",
                         error: "The agent stopped before it could read your answer. Try again.")
      end

      def receipt = render_component(options: DATABASES, choice: [ "sqlite" ])

      def display = render_component(options: STEPS)
    end
  end
end

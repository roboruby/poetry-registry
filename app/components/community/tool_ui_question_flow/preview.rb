# frozen_string_literal: true

module Community
  module ToolUiQuestionFlow
    class Preview < Poetry::Core::Preview::Base
      STEPS = [
        { id: "stack", title: "Pick a stack", items: [ { id: "rails", label: "Rails" }, { id: "hanami", label: "Hanami" } ] },
        { id: "extras", title: "Add extras", selection_mode: :multi,
          items: [ { id: "auth", label: "Authentication" }, { id: "jobs", label: "Background jobs" } ] }
      ].freeze

      def default
        render_component(steps: STEPS)
      end

      def progressive
        render_component(step: 2, back: true, title: "Which database?", default_value: [ "postgres" ],
                         items: [ { id: "postgres", label: "PostgreSQL" }, { id: "sqlite", label: "SQLite" } ])
      end

      def receipt
        render_component(choice: { title: "Project set up", summary: [ { label: "Stack", value: "Rails" }, { label: "Extras", value: "Authentication" } ] })
      end
    end
  end
end

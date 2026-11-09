# frozen_string_literal: true

module Community
  module AssistantUiElementsCodeRunner
    # A snippet with a run control: the language, the time it took, a play
    # button (a form posting to run_url; a disabled spinner while running),
    # the code, and below it the run's output, one line per row, error
    # lines in the destructive colour and a pulsing caret while running.
    #
    # Adapted from @assistant-ui/elements-code-runner (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # onRun becomes a form to run_url; the host answers with a Turbo Stream
    # that re-renders the runner with the new state: and output:.
    #
    # @example An idle snippet
    #   <%= assistant_ui_elements_code_runner(language: "ruby", code: "puts 1 + 1", run_url: run_path(snippet)) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_code_runner

      STATES = %w[idle running ok error].freeze

      AGENT_RULES = [
        "state: is idle, running, ok or error; the server sets it. output: is an array of line strings, shown unless idle.",
        "run_url: draws the play button as a POST form; state running draws a disabled spinner instead and no form."
      ].freeze

      option :language, :string, required: true, doc: "The language label."
      option :code, :string, required: true, doc: "The snippet."
      option :state, :string, default: "idle", doc: "idle, running, ok or error."
      option :output, ActiveModel::Type::Value.new, default: [], doc: "Output lines."
      option :duration_ms, :integer, doc: "How long the run took, in milliseconds."
      option :run_url, :string, doc: "Where the play button posts."

      validates :state, inclusion: { in: STATES }

      part "assistant-ui-elements-code-runner", "The runner (data-state)",
           states: { "data-state" => { condition: "the run state", values: STATES } }
      part "assistant-ui-elements-code-runner-header", "Language, duration and run control"
      part "assistant-ui-elements-code-runner-language", "The language label"
      part "assistant-ui-elements-code-runner-duration", "The run time"
      part "assistant-ui-elements-code-runner-run", "The run button"
      part "assistant-ui-elements-code-runner-code", "The code block"
      part "assistant-ui-elements-code-runner-output", "The output block"
      part "assistant-ui-elements-code-runner-line", "One output line"
      part "assistant-ui-elements-code-runner-caret", "The pulsing caret while running"

      def root_attributes = super("data-state" => state)

      private

      def running? = state == "running"

      def show_duration? = !duration_ms.nil? && !running?

      def show_run? = run_url.present? || running?

      def lines = Array(output).map(&:to_s)

      def icon_tag(name, element) = render(Poetry::Ui::Icon::Component.new(name: name.to_sym, class: css(element), "aria-hidden": "true"))
    end
  end
end

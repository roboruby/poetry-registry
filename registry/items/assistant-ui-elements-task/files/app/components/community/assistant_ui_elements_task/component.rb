# frozen_string_literal: true

module Community
  module AssistantUiElementsTask
    # The elapsed-time clock of a task tool call: the time text drawn at
    # render, kept ticking in the browser while the call runs (started, not
    # completed) and fixed once it has completed. Renders nothing when
    # there is no time to show.
    #
    # Adapted from @assistant-ui/elements-task (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A running task
    #   <%= assistant_ui_elements_task(timing: part[:timing], running: part[:status] == "running") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_task

      AGENT_RULES = [
        "timing: is { started_at:, completed_at: } in epoch milliseconds; running: is whether the tool call is running.",
        "now: (epoch ms) fixes the time a running clock measures against; it then does not tick.",
        "Pure functions (task_state_of, task_label, task_meta, format_elapsed, elapsed_ms) live in Community::AssistantUiElementsTaskHelper."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-task" do
            register
            value :started_at, from: :ticking_started_at, if: :ticking?
          end
        end
      end

      option :timing, ActiveModel::Type::Value.new, doc: "The part's timing: { started_at:, completed_at: } in epoch milliseconds."
      option :running, :boolean, default: false, doc: "Whether the tool call is running; a clock ticks only while it is."
      option :now, :integer,
             doc: "The time a running clock measures against, in epoch ms; set, the clock shows that text and does not tick (defaults to the clock)."

      part "assistant-ui-elements-task", "The elapsed-time text"

      def render? = elapsed.present?

      private

      def helpers_module = Community::AssistantUiElementsTaskHelper

      def elapsed
        ms = now ? helpers_module.elapsed_ms(timing, running:, now:) : helpers_module.elapsed_ms(timing, running:)
        ms && helpers_module.format_elapsed(ms)
      end

      def ticking?
        timing_value(:started_at).present? && timing_value(:completed_at).blank? && running && now.nil?
      end

      def ticking_started_at = timing_value(:started_at)

      def timing_value(key)
        return unless timing.respond_to?(:key?)

        timing[key] || timing[key.to_s]
      end
    end
  end
end

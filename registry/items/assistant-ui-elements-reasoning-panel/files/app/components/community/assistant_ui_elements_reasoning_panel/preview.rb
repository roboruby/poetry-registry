# frozen_string_literal: true

module Community
  module AssistantUiElementsReasoningPanel
    class Preview < Poetry::Core::Preview::Base
      STEPS = [
        { title: "Reading the error", body: "The stack trace points at the session store, not the controller." },
        { title: "Checking the config", body: "Redis is set as the cache store but the session store still uses cookies." },
        { title: "Forming a fix", body: "Move sessions to the cache store and set an expiry so old keys are cleared." }
      ].freeze

      def default
        render_component(steps: STEPS, visible_steps: 3, open: true, resting_label: "Thought for 12s")
      end

      def streaming
        render_component(steps: STEPS, visible_steps: 2, streaming: true, open: true, resting_label: "Thought for 12s", elapsed: "8s")
      end
    end
  end
end

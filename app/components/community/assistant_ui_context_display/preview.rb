# frozen_string_literal: true

module Community
  module AssistantUiContextDisplay
    class Preview < Poetry::Core::Preview::Base
      MESSAGES = [
        { id: "1", role: "user", parts: [], status: "complete", metadata: {} },
        { id: "2", role: "assistant", parts: [], status: "complete",
          metadata: { usage: { input_tokens: 92_000, output_tokens: 56_000 } } }
      ].freeze

      def ring
        render_component(variant: :ring, model_context_window: 200_000, messages: MESSAGES)
      end

      def bar
        render_component(variant: :bar, model_context_window: 200_000, messages: MESSAGES)
      end

      def text
        render_component(variant: :text, model_context_window: 200_000, usage: { total_tokens: 48_200 })
      end
    end
  end
end

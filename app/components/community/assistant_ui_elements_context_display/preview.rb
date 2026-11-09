# frozen_string_literal: true

module Community
  module AssistantUiElementsContextDisplay
    class Preview < Poetry::Core::Preview::Base
      USAGE = { total_tokens: 148_000, input_tokens: 92_000, cached_input_tokens: 12_000, output_tokens: 44_000, reasoning_tokens: 12_000 }.freeze

      def ring
        render_component(variant: :ring, model_context_window: 200_000, usage: USAGE)
      end

      def bar
        render_component(variant: :bar, model_context_window: 200_000, usage: USAGE)
      end

      def text
        render_component(variant: :text, model_context_window: 200_000, usage: USAGE)
      end
    end
  end
end

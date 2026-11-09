# frozen_string_literal: true

module Community
  module AssistantUiElementsCostMeter
    class Preview < Poetry::Core::Preview::Base
      LINES = [
        { model: "claude-opus", input_tokens: 48_200, output_tokens: 3_950, cost: "$0.31", share: 0.74 },
        { model: "claude-haiku", input_tokens: 912_500, output_tokens: 12_000, cost: "$0.08", share: 0.19 },
        { model: "embeddings", input_tokens: 999_950, output_tokens: 0, cost: "$0.03", share: 0.07 }
      ].freeze

      def default
        render_component(run_cost: "$0.42", session_cost: "$3.18", lines: LINES)
      end

      def single
        render_component(run_cost: "$0.31", session_cost: "$3.18", lines: LINES.first(1).map { |l| l.merge(share: 1) })
      end
    end
  end
end

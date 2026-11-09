# frozen_string_literal: true

module Community
  module AssistantUiElementsCostMeter
    # What a run spent, split by model: the run cost beside the session
    # total, a stacked share bar and one row per model with its token counts
    # and cost. The host sends a new meter through a Turbo Stream as the run
    # spends.
    #
    # Adapted from assistant-ui's elements-cost-meter (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Its formatTokenCount (elements-tokens) is ported inline as Tokens.
    #
    # @example
    #   <%= assistant_ui_elements_cost_meter(run_cost: "$0.42", session_cost: "$3.18",
    #         lines: [{ model: "claude-opus", input_tokens: 48_200, output_tokens: 3_950, cost: "$0.31", share: 0.74 }]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_cost_meter

      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "lines: is a list of { model:, input_tokens:, output_tokens:, cost:, share: } hashes; share is 0..1 and cost is a preformatted string.",
        "A line whose share rounds to 0 draws no segment in the bar but keeps its row."
      ].freeze

      option :run_cost, :string, required: true, doc: "The run's cost, preformatted."
      option :session_cost, :string, required: true, doc: "The session's cost, preformatted."
      option :lines, ActiveModel::Type::Value.new, default: [], doc: "Per-model lines: { model:, input_tokens:, output_tokens:, cost:, share: }."

      part "assistant-ui-elements-cost-meter", "The meter root"
      part "assistant-ui-elements-cost-meter-run", "The run cost"
      part "assistant-ui-elements-cost-meter-session", "The session cost, at the end of the header"
      part "assistant-ui-elements-cost-meter-bar", "The stacked share bar"
      part "assistant-ui-elements-cost-meter-segment", "One model's share, a meter"
      part "assistant-ui-elements-cost-meter-line", "One model's row"
      part "assistant-ui-elements-cost-meter-tokens", "A row's input and output token counts"
      part "assistant-ui-elements-cost-meter-cost", "A row's cost"

      private

      def mono = Community::AssistantUiElementsSurfacesHelper::MONO

      def rows = Array(lines).map { |line| line.to_h.symbolize_keys }

      # Segments of the bar: [row, width, index], skipping those that announce 0.
      def segments
        rows.each_with_index.filter_map do |line, i|
          width = RANGE.pct(line[:share], 1)
          [ line, width, i ] unless RANGE.announced(width).zero?
        end
      end

      def segment_color(index)
        case index
        when 0 then css(:segment_first)
        when 1 then css(:segment_second)
        else css(:segment_rest)
        end
      end

      def tokens_text(line)
        "#{Tokens.format(line[:input_tokens])} in · #{Tokens.format(line[:output_tokens])} out"
      end
    end
  end
end

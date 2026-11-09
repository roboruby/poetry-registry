# frozen_string_literal: true

module Community
  module AssistantUiElementsContextBreakdown
    # How a model's context window is spent: a header with used / limit, a
    # stacked bar with one meter per segment, a legend row per segment and
    # the headroom left.
    #
    # Adapted from assistant-ui elements-context-breakdown (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_context_breakdown(segments: [{ label: "System", tokens: 3200 }], limit: 200_000) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_context_breakdown

      Range = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "segments: is an array of { label:, tokens:, tint: nil }; tint is a background class, nil takes bg-chart-1 to bg-chart-5 by position.",
        "limit: is the window size in tokens; the total warns above 85 percent."
      ].freeze

      option :segments, ActiveModel::Type::Value.new, default: [].freeze, doc: "Segments: an array of { label:, tokens:, tint: nil } hashes."
      option :limit, :integer, default: 0, doc: "The context window size, in tokens."

      part "assistant-ui-elements-context-breakdown", "The card"
      part "assistant-ui-elements-context-breakdown-total", "The used / limit figure",
           states: { "data-pressure" => { condition: "used above 85 percent of the limit", values: %w[high] } }
      part "assistant-ui-elements-context-breakdown-bar", "The stacked bar"
      part "assistant-ui-elements-context-breakdown-segment", "One segment's meter in the bar"
      part "assistant-ui-elements-context-breakdown-row", "One legend row"
      part "assistant-ui-elements-context-breakdown-headroom", "The headroom legend row"

      private

      def rows
        @rows ||= segments.each_with_index.map do |segment, index|
          segment = segment.to_h.symbolize_keys
          tokens = segment[:tokens].to_i
          width = Range.pct(tokens, limit)
          {
            label: segment[:label].to_s,
            tokens:,
            width:,
            announced: Range.announced(width),
            tint: segment[:tint].presence || Style::TINTS[index % Style::TINTS.size]
          }
        end
      end

      def used = rows.sum { it[:tokens] }

      def pressure = limit.zero? ? 0 : used.fdiv(limit)

      def headroom = [ 0, limit - used ].max

      def fmt(number) = helpers.number_with_delimiter(number, delimiter: ",")
    end
  end
end

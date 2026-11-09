# frozen_string_literal: true

module Community
  module AssistantUiElementsScoreBreakdown
    # A total score over out_of with a verdict pill, and one row per visible
    # criterion: label, weight, score, a thin meter and an optional note.
    #
    # Adapted from @assistant-ui/elements-score-breakdown (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_score_breakdown(verdict: "Strong", total: 7.9, out_of: 10, criteria: [{ label: "Correctness", score: 9.0, weight: 3 }], visible_count: 1) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_score_breakdown

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "criteria: are hashes {label:, score:, weight:, note:}; note is optional.",
        "visible_count: criteria show; re-render the root by id: with a larger count as each arrives.",
        "The verdict pill tone follows total / out_of: >= 0.75 good, >= 0.5 fair, else poor (data-tone)."
      ].freeze

      option :verdict, :string, default: "", doc: "The verdict pill text."
      option :total, ActiveModel::Type::Value.new, default: 0, doc: "The total score."
      option :out_of, ActiveModel::Type::Value.new, default: 10, doc: "The score the total is out of."
      option :criteria, ActiveModel::Type::Value.new, default: [], doc: "Rows {label:, score:, weight:, note:}."
      option :visible_count, ActiveModel::Type::Value.new, default: 0, doc: "How many criteria show."
      option :id, :string, default: nil, doc: "DOM id of the root, for re-rendering by id."

      part "assistant-ui-elements-score-breakdown", "The breakdown root"
      part "assistant-ui-elements-score-breakdown-total", "The total"
      part "assistant-ui-elements-score-breakdown-out-of", "The out-of figure"
      part "assistant-ui-elements-score-breakdown-verdict", "The verdict pill"
      part "assistant-ui-elements-score-breakdown-criteria", "The criteria list"
      part "assistant-ui-elements-score-breakdown-criterion", "One criterion row"
      part "assistant-ui-elements-score-breakdown-label", "A criterion label"
      part "assistant-ui-elements-score-breakdown-weight", "A criterion weight"
      part "assistant-ui-elements-score-breakdown-score", "A criterion score"
      part "assistant-ui-elements-score-breakdown-meter", "A score meter"
      part "assistant-ui-elements-score-breakdown-meter-fill", "A meter fill"
      part "assistant-ui-elements-score-breakdown-note", "A criterion note"

      def rows
        RANGE.take(Array(criteria).map { |row| row.to_h.symbolize_keys }, visible_count)
      end

      def tone
        ratio = out_of.zero? ? 0 : total.fdiv(out_of)
        if ratio >= 0.75 then "good"
        elsif ratio >= 0.5 then "fair"
        else "poor"
        end
      end

      def tone_class = Style::TONES.fetch(tone)

      # JavaScript's toFixed(1).
      def fixed(number) = format("%.1f", number)

      # A number as JavaScript prints it: 10 not 10.0, 1.5 stays.
      def js(number)
        number.is_a?(Float) && number.finite? && number == number.floor ? number.to_i.to_s : number.to_s
      end

      def share(score) = RANGE.pct(score, out_of)
      def width(score) = js(share(score).round(4))
      def announced(score) = RANGE.announced(share(score))

      def root_options = id.present? ? root_attributes(id: id) : root_attributes

      private

      def mono = SURFACES::MONO
    end
  end
end

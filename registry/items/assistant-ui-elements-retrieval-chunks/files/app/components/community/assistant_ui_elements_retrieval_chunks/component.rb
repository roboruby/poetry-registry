# frozen_string_literal: true

module Community
  module AssistantUiElementsRetrievalChunks
    # A retrieval's result: the query it ran in a pill, a count line (or a
    # shimmering "Retrieving" while it searches) and the first visible_count
    # passages, each with its source, locator, score and a thin relevance
    # meter. The host sends new chunks through a Turbo Stream; each chunk has
    # a stable DOM id when the root has one.
    #
    # Adapted from assistant-ui's elements-retrieval-chunks (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_retrieval_chunks(id: "retrieval_1", query: "refund policy", chunks: [{ id: "c1", source: "faq.md", locator: "§3", score: 0.91, text: "Refunds are issued within five days." }], visible_count: 1) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_retrieval_chunks

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      option :query, :string, required: true, doc: "The query the retrieval ran."
      option :chunks, ActiveModel::Type::Value.new, default: [], doc: "List of { id:, source:, locator:, score:, text: }; score is 0 to 1."
      option :visible_count, :integer, default: 0, doc: "How many chunks to show."
      option :searching, :boolean, default: false, doc: "Shows a shimmering Retrieving instead of the passage count."
      option :id, :string, doc: "The root's DOM id; each chunk takes <id>_chunk_<chunk id>."

      part "assistant-ui-elements-retrieval-chunks", "The root"
      part "assistant-ui-elements-retrieval-chunks-query", "The query pill"
      part "assistant-ui-elements-retrieval-chunks-status", "The count line or Retrieving"
      part "assistant-ui-elements-retrieval-chunks-chunks", "The list of passages"
      part "assistant-ui-elements-retrieval-chunks-chunk", "One passage"
      part "assistant-ui-elements-retrieval-chunks-source", "A passage's source"
      part "assistant-ui-elements-retrieval-chunks-locator", "A passage's locator"
      part "assistant-ui-elements-retrieval-chunks-score", "A passage's score; data-high at 0.8 or more"
      part "assistant-ui-elements-retrieval-chunks-text", "A passage's text"
      part "assistant-ui-elements-retrieval-chunks-meter", "A passage's relevance track"
      part "assistant-ui-elements-retrieval-chunks-meter-fill", "A passage's relevance fill"

      def root_attributes
        id.present? ? super({ id: id }) : super
      end

      private

      def chunk_list = Array(chunks).map { |c| c.to_h.symbolize_keys }

      def shown = RANGE.take(chunk_list, visible_count)

      def chunk_dom_id(chunk) = id.present? ? "#{id}_chunk_#{chunk[:id]}" : nil

      def score_of(chunk) = chunk[:score].is_a?(Numeric) ? chunk[:score] : 0

      def score_text(chunk) = format("%.2f", score_of(chunk))

      def high?(chunk) = score_of(chunk) >= 0.8

      def width(chunk)
        value = RANGE.pct(score_of(chunk), 1)
        value == value.to_i ? "#{value.to_i}%" : "#{value.round(4)}%"
      end

      def announced_value(chunk) = RANGE.announced(RANGE.pct(score_of(chunk), 1))

      def score_class(chunk)
        class_names(SURFACES::MONO, "shrink-0 tabular-nums", high?(chunk) ? "text-success" : "text-muted-foreground")
      end
    end
  end
end

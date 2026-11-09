# frozen_string_literal: true

module Community
  module AssistantUiElementsSpecSheet
    # A titled card of label and value rows. Only the first visible_count rows
    # show, so a host streaming rows in re-renders the card by its id.
    #
    # Adapted from @assistant-ui/elements-spec-sheet (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_spec_sheet(title: "Laptop", rows: [{ label: "Memory", value: "32 GB" }], visible_count: 1, id: "spec_1") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_spec_sheet

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "rows: are hashes {label:, value:, emphasis:}; only the first visible_count are rendered (clamped to the row count).",
        "id: becomes the root's DOM id so the host can replace the card as rows arrive."
      ].freeze

      option :title, :string, doc: "The card title."
      option :rows, ActiveModel::Type::Value.new, default: [], doc: "Rows {label:, value:, emphasis:}."
      option :visible_count, ActiveModel::Type::Value.new, default: 0, doc: "How many rows show."
      option :subtitle, :string, default: nil, doc: "A muted line under the title."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-spec-sheet", "The card root"
      part "assistant-ui-elements-spec-sheet-title", "The title"
      part "assistant-ui-elements-spec-sheet-subtitle", "The subtitle"
      part "assistant-ui-elements-spec-sheet-rows", "The rows list"
      part "assistant-ui-elements-spec-sheet-row", "One row (data-emphasis)"
      part "assistant-ui-elements-spec-sheet-label", "A row's label"
      part "assistant-ui-elements-spec-sheet-value", "A row's value"

      def visible_rows
        RANGE.take(Array(rows).map { |row| row.to_h.symbolize_keys }, visible_count)
      end

      private

      def mono = SURFACES::MONO
    end
  end
end

# frozen_string_literal: true

require "zlib"

module Community
  module AssistantUiElementsCodeDiff
    # A unified diff in a small card for chat: the file name and the +/-
    # counts in a header, then one row per line with a gutter mark (+, the
    # unicode minus, or blank), added rows tinted green and removed rows red.
    # Rows fade in one after another, 60 ms apart; reduced motion shows them
    # at once. A long line scrolls sideways inside the card. Each row's id
    # is the original's key (cycle, index and text): a Turbo morph keeps a
    # row whose key is unchanged, still, and draws one whose key changed
    # anew, so it fades in again; a new cycle: plays every row again. A Turbo
    # replace of the card plays every row.
    #
    # lines: are hashes {kind: "context" | "added" | "removed", text:}.
    #
    # Adapted from assistant-ui's elements-code-diff (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_code_diff(filename: "user.rb", additions: 1, deletions: 1,
    #         lines: [{kind: "removed", text: "a = 1"}, {kind: "added", text: "a = 2"}]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_code_diff

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      GUTTER = { "context" => "", "added" => "+", "removed" => "−" }.freeze
      STEP_MS = 60

      AGENT_RULES = [
        "lines: is a list of {kind: 'context' | 'added' | 'removed', text:}; additions: and deletions: are the counts shown in the header.",
        "cycle: (an integer) plays the rows' entrance again when it changes; give the card a stable id: when a Turbo Stream renders it."
      ].freeze

      option :filename, :string, doc: "The file name in the header."
      option :additions, :integer, default: 0, doc: "The added-lines count."
      option :deletions, :integer, default: 0, doc: "The removed-lines count."
      option :lines, ActiveModel::Type::Value.new, default: [], doc: "Rows as {kind:, text:}."
      option :cycle, :integer, default: 0, doc: "Part of each row's key: a new value plays every row's entrance again."

      part "assistant-ui-elements-code-diff", "The card"
      part "assistant-ui-elements-code-diff-header", "File name and counts"
      part "assistant-ui-elements-code-diff-filename", "The file name"
      part "assistant-ui-elements-code-diff-counts", "The +/- counts"
      part "assistant-ui-elements-code-diff-scroll", "The sideways scroller"
      part "assistant-ui-elements-code-diff-surface", "The block wrapping all rows"
      part "assistant-ui-elements-code-diff-row", "One diff line; its id is the card's id, the cycle, its index and its text's checksum",
           states: { "data-kind" => { condition: "the line's kind", values: %w[context added removed] } }
      part "assistant-ui-elements-code-diff-gutter", "The +/minus mark"
      part "assistant-ui-elements-code-diff-text", "The line's text"

      def root_attributes
        super({ "id" => card_id })
      end

      private

      def card_id = @card_id ||= poetry_instance_id("assistant-ui-elements-code-diff")

      # The original's key, `${cycle}-${i}-${line.text}`, as an id a morph
      # pairs rows by.
      def row_id(index, text) = "#{card_id}-#{cycle.to_i}-#{index}-#{Zlib.crc32(text).to_s(36)}"

      def rows
        Array(lines).each_with_index.map do |line, i|
          line = line.to_h.transform_keys(&:to_sym)
          kind = line[:kind].to_s
          kind = "context" unless GUTTER.key?(kind)
          text = line[:text].to_s
          { kind: kind, text: text, gutter: GUTTER[kind], delay: "#{i * STEP_MS}ms", id: row_id(i, text) }
        end
      end

      def row_attributes(row)
        element_attributes(:row, { "id" => row[:id], "class" => class_names(css(:row), css(:"row_#{row[:kind]}")),
                                   "data-kind" => row[:kind],
                                   "style" => "animation-delay: #{row[:delay]}" })
      end
    end
  end
end

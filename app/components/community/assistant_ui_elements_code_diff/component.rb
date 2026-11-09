# frozen_string_literal: true

module Community
  module AssistantUiElementsCodeDiff
    # A unified diff in a small card for chat: the file name and the +/-
    # counts in a header, then one row per line with a gutter mark (+, the
    # unicode minus, or blank), added rows tinted green and removed rows red.
    # Rows fade in one after another, 60 ms apart; reduced motion shows them
    # at once. A long line scrolls sideways inside the card.
    #
    # lines: are hashes {kind: "context" | "added" | "removed", text:}.
    #
    # Adapted from assistant-ui's elements-code-diff (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui. The
    # original's cycle prop (React's key to replay the animation) is dropped:
    # a Turbo replace of the component replays it.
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
        "lines: is a list of {kind: 'context' | 'added' | 'removed', text:}; additions: and deletions: are the counts shown in the header."
      ].freeze

      option :filename, :string, doc: "The file name in the header."
      option :additions, :integer, default: 0, doc: "The added-lines count."
      option :deletions, :integer, default: 0, doc: "The removed-lines count."
      option :lines, ActiveModel::Type::Value.new, default: [], doc: "Rows as {kind:, text:}."

      part "assistant-ui-elements-code-diff", "The card"
      part "assistant-ui-elements-code-diff-header", "File name and counts"
      part "assistant-ui-elements-code-diff-filename", "The file name"
      part "assistant-ui-elements-code-diff-counts", "The +/- counts"
      part "assistant-ui-elements-code-diff-scroll", "The sideways scroller"
      part "assistant-ui-elements-code-diff-surface", "The block wrapping all rows"
      part "assistant-ui-elements-code-diff-row", "One diff line",
           states: { "data-kind" => { condition: "the line's kind", values: %w[context added removed] } }
      part "assistant-ui-elements-code-diff-gutter", "The +/minus mark"
      part "assistant-ui-elements-code-diff-text", "The line's text"

      private

      def rows
        Array(lines).each_with_index.map do |line, i|
          line = line.to_h.transform_keys(&:to_sym)
          kind = line[:kind].to_s
          kind = "context" unless GUTTER.key?(kind)
          { kind: kind, text: line[:text].to_s, gutter: GUTTER[kind], delay: "#{i * STEP_MS}ms" }
        end
      end

      def row_attributes(row)
        element_attributes(:row, { "class" => class_names(css(:row), css(:"row_#{row[:kind]}")),
                                   "data-kind" => row[:kind],
                                   "style" => "animation-delay: #{row[:delay]}" })
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module AssistantUiElementsReviewableDiff
    # A unified diff split into hunks the person keeps or discards one by
    # one, with a count of what is kept and an Apply button that unlocks when
    # every hunk is decided. Each keep, discard and apply is a form posting to
    # the URL the host passes; a controller records the decision in the DOM
    # at once (hunk dimmed, buttons swapped for the decision, counts and Apply
    # recounted) while the form posts, and puts it back if the post fails.
    #
    # Adapted from @assistant-ui/elements-reviewable-diff (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_reviewable_diff(filename: "app/models/session.rb", id: "review_r1",
    #         hunks: [{ id: "h1", range: "@@ -1,2 +1,2 @@", decision: "pending", lines: [{ kind: "added", text: "x" }] }],
    #         keep_url: keep_review_path, discard_url: discard_review_path, apply_url: apply_review_path) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_reviewable_diff

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      GUTTER = { "context" => "", "added" => "+", "removed" => "−" }.freeze

      AGENT_RULES = [
        "hunks: is [{id:, range:, decision: \"pending\" | \"kept\" | \"discarded\", lines: [{kind: \"context\" | \"added\" | \"removed\", text:}]}].",
        "keep_url:, discard_url:, apply_url: are POST targets; keep and discard send hunk_id. A missing url drops its button.",
        "id: names the root; each hunk's DOM id is <id>_hunk_<hunk id>."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-elements-reviewable-diff" do
            register
            action :decide, on: "submit"
            action :settled, on: "turbo:submit-end"
            action :morphed, on: "turbo:morph-element"
          end
        end
      end

      option :filename, :string, required: true, doc: "The file the diff changes."
      option :hunks, ActiveModel::Type::Value.new, default: [], doc: "Hunks {id:, range:, decision:, lines:}."
      option :keep_url, :string, default: nil, doc: "POST target for Keep (sends hunk_id); absent drops the button."
      option :discard_url, :string, default: nil, doc: "POST target for Discard (sends hunk_id); absent drops the button."
      option :apply_url, :string, default: nil, doc: "POST target for Apply; absent drops the button."
      option :id, :string, default: nil, doc: "The root's DOM id; hunks take <id>_hunk_<hunk id>."

      part "assistant-ui-elements-reviewable-diff", "The diff card"
      part "assistant-ui-elements-reviewable-diff-header", "Filename and kept count"
      part "assistant-ui-elements-reviewable-diff-filename", "The filename"
      part "assistant-ui-elements-reviewable-diff-kept", "The kept count"
      part "assistant-ui-elements-reviewable-diff-hunk", "One hunk (data-hunk-id, data-decision)"
      part "assistant-ui-elements-reviewable-diff-range", "A hunk's range header"
      part "assistant-ui-elements-reviewable-diff-actions", "A hunk's buttons or decision"
      part "assistant-ui-elements-reviewable-diff-discard", "The Discard button"
      part "assistant-ui-elements-reviewable-diff-keep", "The Keep button"
      part "assistant-ui-elements-reviewable-diff-decision", "The decision label"
      part "assistant-ui-elements-reviewable-diff-lines", "A hunk's line scroller"
      part "assistant-ui-elements-reviewable-diff-line", "One diff line (data-kind)"
      part "assistant-ui-elements-reviewable-diff-gutter", "A line's +/- gutter"
      part "assistant-ui-elements-reviewable-diff-footer", "Review status and Apply"
      part "assistant-ui-elements-reviewable-diff-left", "The left-to-review text"
      part "assistant-ui-elements-reviewable-diff-apply", "The Apply button"

      def root_attributes
        id.present? ? super("id" => id) : super
      end

      def items
        Array(hunks).map do |hunk|
          hunk = hunk.to_h.symbolize_keys
          hunk.merge(decision: (hunk[:decision].presence || "pending").to_s, lines: Array(hunk[:lines]).map { _1.to_h.symbolize_keys })
        end
      end

      def kept_count = items.count { _1[:decision] == "kept" }

      def pending_count = items.count { _1[:decision] == "pending" }

      def actionable?(hunk) = hunk[:decision] == "pending" && (keep_url.present? || discard_url.present?)

      def hunk_id(hunk) = id.present? ? "#{id}_hunk_#{hunk[:id]}" : nil

      def gutter(line) = GUTTER.fetch(line[:kind].to_s, "")

      def left_text = pending_count.positive? ? "#{pending_count} left to review" : "All reviewed"

      private

      def mono = SURFACES::MONO
      def code_scroll = SURFACES::CODE_SCROLL
      def code_surface = SURFACES::CODE_SURFACE
      def ink_button = SURFACES::INK_BUTTON
    end
  end
end

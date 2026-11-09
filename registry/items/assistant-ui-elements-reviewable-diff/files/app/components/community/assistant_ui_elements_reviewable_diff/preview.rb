# frozen_string_literal: true

module Community
  module AssistantUiElementsReviewableDiff
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          filename: "app/models/session.rb",
          id: "review_preview",
          keep_url: "/reviews/r1/keep",
          discard_url: "/reviews/r1/discard",
          apply_url: "/reviews/r1/apply",
          hunks: [
            { id: "h1", range: "@@ -12,4 +12,5 @@", decision: "kept", lines: [ { kind: "context", text: "  def expired?" }, { kind: "removed", text: "    created_at < 1.day.ago" }, { kind: "added", text: "    last_seen_at < IDLE_TIMEOUT.ago" }, { kind: "context", text: "  end" } ] },
            { id: "h2", range: "@@ -30,3 +31,6 @@", decision: "pending", lines: [ { kind: "context", text: "  def touch!" }, { kind: "added", text: "    return if last_seen_at&.after?(1.minute.ago)" } ] }
          ]
        )
      end
    end
  end
end

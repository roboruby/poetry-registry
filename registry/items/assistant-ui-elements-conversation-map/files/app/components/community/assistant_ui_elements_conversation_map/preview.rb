# frozen_string_literal: true

module Community
  module AssistantUiElementsConversationMap
    class Preview < Poetry::Core::Preview::Base
      ENTRIES = [
        { id: "m1", title: "Plan the migration", preview: "Which tables move first and how long the lock lasts." },
        { id: "m2", title: "Backfill strategy", preview: "Batch the copy in chunks of ten thousand rows." },
        { id: "m3", title: "Rollback plan", preview: "Keep the old columns until the new reads settle." }
      ].freeze

      def default = render_component(entries: ENTRIES, active_id: "m2", visible_ids: %w[m1])
      def left = render_component(entries: ENTRIES, active_id: "m1", side: :left)
    end
  end
end

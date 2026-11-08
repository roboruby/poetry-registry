# frozen_string_literal: true

module Community
  module SupabaseRealtimeChatNextjs
    class Preview < Poetry::Core::Preview::Base
      HISTORY = [
        { id: "1", content: "Is the deploy still on for today?", user: { name: "Sam" }, created_at: "2026-11-08T09:02:00Z" },
        { id: "2", content: "Yes, after lunch.", user: { name: "Ada" }, created_at: "2026-11-08T09:04:00Z" }
      ].freeze

      def default = render_component(room_name: "general", username: "Ada", messages: HISTORY)
      def empty = render_component(room_name: "general", username: "Ada")
    end
  end
end

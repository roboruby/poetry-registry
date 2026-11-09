# frozen_string_literal: true

module Community
  module AssistantUiThreadList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(current_id: "t2", new_url: "/threads/new", thread_url: "/threads/:id", rename_url: "/threads/:id",
                         archive_url: "/threads/:id/archive", delete_url: "/threads/:id", threads: [
                           { id: "t1", title: "Turbo Streams for chat", status: "regular", updated_at: 1.hour.ago, running: true },
                           { id: "t2", title: "Pricing page copy", status: "regular", updated_at: 3.hours.ago },
                           { id: "t3", title: "Deploy to Cloudflare", status: "regular", updated_at: 1.day.ago },
                           { id: "t4", title: nil, status: "regular", updated_at: 4.days.ago }
                         ])
      end

      def loading
        render_component(loading: true, new_url: "/threads/new", thread_url: "/threads/:id")
      end
    end
  end
end

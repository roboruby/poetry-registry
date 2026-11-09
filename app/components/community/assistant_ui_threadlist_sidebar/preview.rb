# frozen_string_literal: true

module Community
  module AssistantUiThreadlistSidebar
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(current_id: "t1", new_url: "/threads/new", thread_url: "/threads/:id", rename_url: "/threads/:id",
                         archive_url: "/threads/:id/archive", delete_url: "/threads/:id", threads: [
                           { id: "t1", title: "Plan the Solid Queue migration", status: "regular", updated_at: 1.hour.ago },
                           { id: "t2", title: "Draft the release notes", status: "regular", updated_at: 2.hours.ago },
                           { id: "t3", title: "Why is CI slow on main?", status: "regular", updated_at: 1.day.ago, running: true },
                           { id: "t4", title: "Kamal deploy checklist", status: "regular", updated_at: 7.days.ago }
                         ])
      end
    end
  end
end

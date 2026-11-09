# frozen_string_literal: true

module Community
  module AssistantUiElementsThreadList
    class Preview < Poetry::Core::Preview::Base
      THREADS = [
        { id: "th_1", title: "Retry failed Solid Queue jobs", time: "9:41" },
        { id: "th_2", title: "Why is this N+1 back in the orders page?", time: "9:12", unread: true },
        { id: "th_3", title: "Draft the Rails 8.1 upgrade notes", time: "8:30", unread: true }
      ].freeze

      def default
        render_component(threads: THREADS, select_url: "/threads/select", rename_url: "/threads/rename",
                         delete_url: "/threads/destroy")
      end

      def display_only
        render_component(threads: THREADS, active_index: 2)
      end
    end
  end
end

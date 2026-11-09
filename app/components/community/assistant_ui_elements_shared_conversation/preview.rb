# frozen_string_literal: true

module Community
  module AssistantUiElementsSharedConversation
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          title: "Mutex vs semaphore",
          shared_by: "Priya",
          shared_at: "Nov 6",
          turns: [
            { id: "s1", role: "user", text: "What is the difference between a mutex and a semaphore?" },
            { id: "s2", role: "assistant", text: "A mutex lets one thread hold a lock at a time. A semaphore keeps a count, so several holders can share it." }
          ],
          continue_url: "/shares/abc123/continue"
        )
      end
    end
  end
end

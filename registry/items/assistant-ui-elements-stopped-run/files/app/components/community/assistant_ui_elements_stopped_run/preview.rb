# frozen_string_literal: true

module Community
  module AssistantUiElementsStoppedRun
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          words: "The migration adds a nullable column first, and only then".split,
          reason: "stopped by you",
          continue_url: "/messages/m1/continue",
          discard_url: "/messages/m1/discard",
          id: "message_m1"
        )
      end
    end
  end
end

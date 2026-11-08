# frozen_string_literal: true

module Community
  module ManifestChatConversation
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(messages: [
          { content: "Hey! Check out this new feature we just shipped", author: "Sarah", avatar_fallback: "S", time: "10:30 AM" },
          { content: "Oh wow, that looks amazing! How long did it take to build?", author: "You", avatar_fallback: "Y",
            time: "10:31 AM", own: true, status: :read }
        ])
      end

      def empty
        render_component(messages: [])
      end
    end
  end
end

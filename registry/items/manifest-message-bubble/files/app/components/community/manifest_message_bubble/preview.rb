# frozen_string_literal: true

module Community
  module ManifestMessageBubble
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Hey! How are you doing today?", avatar_fallback: "S", author: "Sarah", time: "Dec 8, 10:30 AM")
      end

      def own
        render_component(text: "I'm doing great, thanks for asking!", time: "Dec 8, 10:31 AM", own: true, status: :read)
      end

      def reactions
        render_component(variant: :reactions, text: "We just hit 10,000 users!", avatar_fallback: "T", time: "Dec 8, 4:20 PM",
          reactions: [ { emoji: "🎉", count: 5 }, { emoji: "❤️", count: 3 }, { emoji: "👏", count: 2 } ])
      end

      def voice
        render_component(variant: :voice, duration: "0:42", avatar_fallback: "M", time: "Dec 8, 3:15 PM")
      end
    end
  end
end

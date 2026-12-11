# frozen_string_literal: true

module Community
  module AstryxComponentChatMessageBubble
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component { "Here is the summary you asked for." }
      end

      def ghost
        render_component(variant: :ghost) { "Looks good. Ship it." }
      end

      def grouped
        render_component(group: :first, name: "Astra") { "First of a run." }
      end

      def with_metadata
        render_component do |bubble|
          bubble.with_metadata { "9:16 AM" }
          "The changes look great."
        end
      end
    end
  end
end

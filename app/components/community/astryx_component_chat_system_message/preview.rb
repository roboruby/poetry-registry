# frozen_string_literal: true

module Community
  module AstryxComponentChatSystemMessage
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Conversation marked as resolved" }
      def divider = render_component(variant: :divider) { "March 15, 2026" }
    end
  end
end

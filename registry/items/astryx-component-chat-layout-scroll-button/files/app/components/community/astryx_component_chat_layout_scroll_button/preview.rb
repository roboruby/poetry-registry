# frozen_string_literal: true

module Community
  module AstryxComponentChatLayoutScrollButton
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(visible: true)
      end

      def expanded
        render_component(visible: true, label: "New messages")
      end

      def hidden
        render_component(visible: false)
      end

      def label_held_back
        render_component(visible: true, label: "New messages", expanded: false)
      end
    end
  end
end

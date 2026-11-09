# frozen_string_literal: true

module Community
  module AssistantUiElementsMobileComposer
    class Preview < Poetry::Core::Preview::Base
      ACTIONS = [ "Summarise this", "Translate", "Make it shorter", "Explain like I'm five" ].freeze
      URLS = { action_url: "/chat/actions", send_url: "/chat/messages", stop_url: "/chat/stop" }.freeze

      def default
        render_component(actions: ACTIONS, attachable: true, **URLS)
      end

      def keyboard_open
        render_component(value: "Book a table for two at 8", keyboard_open: true, actions: ACTIONS, attachable: true, **URLS)
      end

      def running
        render_component(value: "Book a table for two at 8", running: true, actions: ACTIONS, attachable: true, **URLS)
      end
    end
  end
end

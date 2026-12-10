# frozen_string_literal: true

module Community
  module AstryxComponentChatComposer
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "chat-composer-preview", url: "#")
      end

      # A reply is running: Stop in place of Send.
      def running
        render_component(id: "chat-composer-preview-running", url: "#", status: :running, stop_url: "#",
                         placeholder: "Send a message to start streaming...")
      end

      # The error bar over the body, flat and compact.
      def with_status
        render_component(id: "chat-composer-preview-status", url: "#", status_type: :error, status_position: :top,
                         status_message: "Failed to send message. Please try again.", elevation: :none, density: :compact)
      end

      def disabled
        render_component(id: "chat-composer-preview-disabled", url: "#", disabled: true,
                         placeholder: "This conversation is closed")
      end
    end
  end
end

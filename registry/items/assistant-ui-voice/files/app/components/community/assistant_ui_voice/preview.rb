# frozen_string_literal: true

module Community
  module AssistantUiVoice
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(voice: nil, connect_url: "/voice/connect")
      end

      def running
        render_component(voice: { status: "running", muted: false, mode: "listening" },
                         mute_url: "/voice/mute", unmute_url: "/voice/unmute", disconnect_url: "/voice/disconnect")
      end

      def orb
        render_component(voice: { status: "running", muted: false, mode: "speaking" }, orb: true, variant: "blue", volume: 0.6)
      end
    end
  end
end

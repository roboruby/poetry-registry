# frozen_string_literal: true

module Community
  module AssistantUiVoiceConversation
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          voice: { status: "running", muted: false, mode: "speaking" },
          messages: [
            { id: "m1", role: "user", parts: [ { type: "text", text: "Can you move my 3pm with Priya to tomorrow?" } ], metadata: { modality: "voice" } },
            { id: "m2", role: "assistant", parts: [ { type: "text", text: "Done. It is now Tuesday at 3pm." } ], metadata: { modality: "voice" } }
          ],
          amplitude: 0.7,
          mute_url: "/voice/mute",
          end_url: "/voice/end"
        )
      end
    end
  end
end

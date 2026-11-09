# frozen_string_literal: true

module Community
  module AssistantUiElementsVoiceConversation
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          mode: "speaking",
          amplitude: 0.7,
          transcript: [ { id: "t1", role: "user", text: "Can you move my 3pm with Priya to tomorrow?" }, { id: "t2", role: "assistant", text: "Done. It is now Tuesday at 3pm." } ],
          mute_url: "/voice/mute",
          interrupt_url: "/voice/interrupt",
          end_url: "/voice/end"
        )
      end
    end
  end
end

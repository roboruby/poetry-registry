# frozen_string_literal: true

module Community
  module AssistantUiElementsChatPanel
    class Preview < Poetry::Core::Preview::Base
      MESSAGES = [
        { id: "p1", role: "user", status: "complete", parts: [ { type: "text", text: "What changed in the last release?" } ] },
        { id: "p2", role: "assistant", status: "complete", parts: [ { type: "text", text: "Two fixes and a new settings page." } ] }
      ].freeze

      def default = render_component(messages: MESSAGES, placeholder: "Ask anything", url: "/messages")

      def typing = render_component(messages: MESSAGES, placeholder: "Ask anything", url: "/messages", typing: true)

      def without_url = render_component(messages: MESSAGES, placeholder: "Ask anything")
    end
  end
end

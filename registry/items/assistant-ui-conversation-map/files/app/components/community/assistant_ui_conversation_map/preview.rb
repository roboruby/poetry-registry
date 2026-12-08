# frozen_string_literal: true

module Community
  module AssistantUiConversationMap
    class Preview < Poetry::Core::Preview::Base
      MESSAGES = [
        { id: "u1", role: "user", status: "complete", parts: [ { id: "u1p", type: "text", text: "How do I add full-text search to a Rails app?" } ] },
        { id: "a1", role: "assistant", status: "complete", parts: [ { id: "a1p", type: "text", text: "Start with a Postgres tsvector column before reaching for a search service." } ] },
        { id: "u2", role: "user", status: "complete", parts: [], attachments: [ { id: "f1", type: "image", name: "schema.png" } ] },
        { id: "a2", role: "assistant", status: "complete", parts: [ { id: "a2t", type: "tool-call", tool_name: "read_schema" } ] }
      ].freeze

      def default = render_component(messages: MESSAGES)
      def left = render_component(messages: MESSAGES, side: :left)
      def sticky = render_component(messages: MESSAGES, sticky: true, side: :left)
    end
  end
end

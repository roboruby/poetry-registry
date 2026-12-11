# frozen_string_literal: true

module Community
  module AstryxComponentChatMessageMetadata
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(timestamp: "2:31 PM", status: :read)
      def sending = render_component(timestamp: "2:31 PM", status: :sending)
      def failed = render_component(timestamp: "2:30 PM", status: :error)
      def footer = render_component(timestamp: "2:32 PM") { "Claude Opus 4.6" }
    end
  end
end

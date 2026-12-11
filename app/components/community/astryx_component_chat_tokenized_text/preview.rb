# frozen_string_literal: true

module Community
  module AstryxComponentChatTokenizedText
    class Preview < Poetry::Core::Preview::Base
      TOKENS = [
        { value: "@cindy", label: "@Cindy", variant: :blue },
        { value: "#bug", label: "#bug", variant: :red }
      ].freeze

      def default = render_component(text: "@cindy filed #bug for the sprint", tokens: TOKENS)
      def plain = render_component(text: "Nothing to replace here")
    end
  end
end

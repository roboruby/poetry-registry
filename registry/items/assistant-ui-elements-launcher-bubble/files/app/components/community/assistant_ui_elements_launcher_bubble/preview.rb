# frozen_string_literal: true

module Community
  module AssistantUiElementsLauncherBubble
    class Preview < Poetry::Core::Preview::Base
      PROMPTS = [ "Track my order", "Change my plan", "Talk to a person" ].freeze

      def default = render_component(greeting: "Hi! How can we help?", prompts: PROMPTS, unread: 2, pick_url: "/prompts", start_url: "/conversations")

      def open = render_component(greeting: "Hi! How can we help?", prompts: PROMPTS, open: true, pick_url: "/prompts", start_url: "/conversations")

      def static = render_component(greeting: "Hi! How can we help?", prompts: PROMPTS, unread: 3, toggle: false)
    end
  end
end

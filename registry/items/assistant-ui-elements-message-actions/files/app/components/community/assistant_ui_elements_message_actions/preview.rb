# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageActions
    class Preview < Poetry::Core::Preview::Base
      TEXT = "The fastest route is the coastal train, about 40 minutes."

      def default
        render_component(text: TEXT, message_id: "m1", reaction_url: "/messages/m1/reaction",
                         regenerate_url: "/messages/m1/regenerate")
      end

      def copied_and_helpful
        render_component(text: TEXT, copied: true, reaction: "up", reaction_url: "/messages/m1/reaction")
      end

      def unhelpful_regenerating
        render_component(text: TEXT, reaction: "down", regenerating: true, reaction_url: "/messages/m1/reaction",
                         regenerate_url: "/messages/m1/regenerate")
      end

      def without_urls
        render_component(text: TEXT)
      end
    end
  end
end

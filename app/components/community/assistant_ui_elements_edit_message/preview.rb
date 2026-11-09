# frozen_string_literal: true

module Community
  module AssistantUiElementsEditMessage
    class Preview < Poetry::Core::Preview::Base
      def bubble = render_component(value: "What changed in the billing API?", discarded_replies: 1, url: "/messages/1")

      def editing
        render_component(value: "Make the summary shorter.", discarded_replies: 2, editing: true, url: "/messages/2")
      end

      def no_url = render_component(value: "Translate it to French.", editing: true)
    end
  end
end

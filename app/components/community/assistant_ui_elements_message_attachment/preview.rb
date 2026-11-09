# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageAttachment
    class Preview < Poetry::Core::Preview::Base
      ATTACHMENTS = [
        { id: "p1", type: "image", name: "storefront-sketch.png", size: "1.2 MB" },
        { id: "p2", type: "document", name: "Q3 board deck.pdf", size: "4.8 MB", pages: 18 },
        { id: "p3", type: "file", name: "survey-results.csv", size: "92 KB" }
      ].freeze

      def default
        render_component(attachments: ATTACHMENTS)
      end
    end
  end
end

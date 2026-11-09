# frozen_string_literal: true

module Community
  module AssistantUiElementsDocumentReference
    class Preview < Poetry::Core::Preview::Base
      ANCHORS = [
        { page: 4, quote: "Either party may terminate this agreement with 30 days' written notice." },
        { page: 17, quote: "Liability is capped at the fees paid in the twelve months before the claim." },
        { page: 17, quote: "The cap does not apply to breaches of confidentiality." },
        { page: 31, quote: "Customer data is deleted within 30 days of termination." }
      ].freeze

      def default
        render_component(title: "Master Services Agreement.pdf", pages: 42, anchors: ANCHORS, active_page: 17,
                         jump_url: "/documents/msa/jump")
      end

      def read_only
        render_component(title: "Master Services Agreement.pdf", pages: 42, anchors: ANCHORS, active_page: 17)
      end
    end
  end
end

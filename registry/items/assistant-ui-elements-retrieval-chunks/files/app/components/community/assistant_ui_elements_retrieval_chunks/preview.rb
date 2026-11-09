# frozen_string_literal: true

module Community
  module AssistantUiElementsRetrievalChunks
    class Preview < Poetry::Core::Preview::Base
      CHUNKS = [
        { id: "c1", source: "billing-faq.md", locator: "§3", score: 0.91, text: "Refunds are issued to the original payment method within five business days of the request being approved by support." },
        { id: "c2", source: "terms-of-service.pdf", locator: "p. 12", score: 0.84, text: "Annual plans may be refunded pro rata within the first thirty days; monthly plans are not refundable once the period starts." },
        { id: "c3", source: "support-macros.json", locator: "#refund-2", score: 0.62, text: "Apologise, confirm the order number, and tell the customer the refund will show on their statement within a week." }
      ].freeze

      def done
        render_component(id: "retrieval_1", query: "refund policy for annual plans", chunks: CHUNKS, visible_count: 3)
      end

      def searching
        render_component(query: "refund policy for annual plans", chunks: CHUNKS, visible_count: 1, searching: true)
      end
    end
  end
end

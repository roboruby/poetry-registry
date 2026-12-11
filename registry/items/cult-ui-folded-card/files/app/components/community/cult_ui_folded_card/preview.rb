# frozen_string_literal: true

module Community
  module CultUiFoldedCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(href: "#", class: "w-full max-w-sm") do |card|
          card.with_preview { "" }
          card.with_title { "Chatbot" }
          card.with_badge { "Next.js" }
          card.with_description { "A chatbot template featuring streaming text responses and a chat UI." }
        end
      end

      def plain_block
        render_component(rows: 3, columns: 5, class: "w-full max-w-sm") do |card|
          card.with_preview { "" }
          card.with_title { "Not a link" }
        end
      end
    end
  end
end

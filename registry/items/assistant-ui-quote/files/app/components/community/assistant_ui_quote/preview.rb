# frozen_string_literal: true

module Community
  module AssistantUiQuote
    class Preview < Poetry::Core::Preview::Base
      QUOTE = { text: "Turbo Streams append each message part as the server renders it.", message_id: "m2" }.freeze

      def block
        render_component(quote: QUOTE)
      end

      def composer
        render_component(piece: :composer, quote: QUOTE)
      end

      def toolbar
        render_component(piece: :toolbar)
      end
    end
  end
end

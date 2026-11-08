# frozen_string_literal: true

module Community
  module MagicuiTypingAnimation
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Typing Animation", as: :h2, class: "text-2xl font-bold")
      end

      def words
        render_component(words: %w[Ruby Rails Poetry], loop: true, cursor_style: :block, class: "text-2xl font-bold")
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiMagicCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "w-80 p-6") { helpers.tag.p("Move the pointer over the card.") }
      end

      def orb
        render_component(mode: :orb, class: "w-80 p-6") { helpers.tag.p("An orb follows the pointer.") }
      end
    end
  end
end

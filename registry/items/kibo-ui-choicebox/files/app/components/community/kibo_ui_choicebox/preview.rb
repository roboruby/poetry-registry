# frozen_string_literal: true

module Community
  module KiboUiChoicebox
    class Preview < Poetry::Core::Preview::Base
      CARDS = [
        { value: "1", title: "Option 1", subtitle: "(the first option)", description: "This is the first option" },
        { value: "2", title: "Option 2", subtitle: "(the second option)", description: "This is the second option" }
      ].freeze

      def default = render_component(name: "plan", value: "1", label: "Plan", items: CARDS)

      def side_by_side
        render_component(name: "plan", value: "1", label: "Plan", class: "grid-cols-2",
                         items: CARDS.map { _1.except(:subtitle) })
      end

      def nothing_chosen = render_component(name: "plan", label: "Plan", items: CARDS)

      def disabled_card
        render_component(name: "plan", value: "1", label: "Plan",
                         items: CARDS.map.with_index { |card, index| index == 1 ? card.merge(disabled: true) : card })
      end
    end
  end
end

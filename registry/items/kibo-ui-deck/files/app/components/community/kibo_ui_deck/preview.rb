# frozen_string_literal: true

module Community
  module KiboUiDeck
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Cards", class: "mx-auto aspect-square w-40") do |deck|
          5.times { |n| deck.with_item(class: "flex-col") { "Card #{n + 1}" } }
          deck.with_empty
        end
      end

      def on_the_third_card
        render_component(label: "Cards", index: 2, class: "mx-auto aspect-square w-40") do |deck|
          5.times { |n| deck.with_item { "Card #{n + 1}" } }
          deck.with_empty
        end
      end

      def empty
        render_component(label: "Cards", index: 2, class: "mx-auto aspect-square w-40") do |deck|
          2.times { |n| deck.with_item { "Card #{n + 1}" } }
          deck.with_empty { "That's everyone" }
        end
      end
    end
  end
end

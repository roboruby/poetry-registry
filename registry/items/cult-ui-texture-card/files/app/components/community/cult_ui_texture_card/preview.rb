# frozen_string_literal: true

module Community
  module CultUiTextureCard
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { |card| sample(card) }
      def styled = render_component(styled: true) { |card| sample(card) }

      private

      def sample(card)
        safe_join([
                    card.header(class: "px-6") do
                      safe_join([ card.title { "Storage" }, card.description { "Your plan includes 50 GB." } ])
                    end,
                    card.separator,
                    card.body { "12 GB used" },
                    card.separator,
                    card.footer { "Renews on the 1st" }
                  ])
      end
    end
  end
end

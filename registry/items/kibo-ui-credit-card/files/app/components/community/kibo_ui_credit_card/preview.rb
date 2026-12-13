# frozen_string_literal: true

module Community
  module KiboUiCreditCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(front_class: "bg-sky-900 text-white", back_class: "bg-sky-900 text-white") do |card|
          card.with_front do
            front_parts(card)
          end
          card.with_back do
            back_parts(card)
          end
        end
      end

      def amex
        render_component(provider: :amex, front_class: "bg-emerald-900 text-white", back_class: "bg-emerald-900 text-white") do |card|
          card.with_front { front_parts(card) }
          card.with_back { back_parts(card) }
        end
      end

      def back_only
        render_component(back_class: "bg-lime-300 text-black") do |card|
          card.with_back { back_parts(card) }
        end
      end

      def front_only
        render_component(front_class: "bg-sky-900 text-white") do |card|
          card.with_front { front_parts(card) }
        end
      end

      private

      def front_parts(card)
        view = card.helpers
        view.safe_join([
          card.chip,
          card.provider_mark(class: "brightness-0 invert"),
          card.holder("John R. Doe", class: "absolute bottom-0 left-0")
        ])
      end

      def back_parts(card)
        view = card.helpers
        view.safe_join([
          card.mag_stripe,
          card.number("0123 4567 8901 2345", class: "absolute bottom-0 left-0"),
          view.tag.div(view.safe_join([ card.expiry("01/24"), card.cvv("123") ]),
                       class: "absolute top-1/2 flex -translate-y-1/2 gap-4")
        ])
      end
    end
  end
end

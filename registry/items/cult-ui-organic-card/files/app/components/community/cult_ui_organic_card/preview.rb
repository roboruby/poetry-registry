# frozen_string_literal: true

module Community
  module CultUiOrganicCard
    class Preview < Poetry::Core::Preview::Base
      SRC = "https://images.unsplash.com/photo-1677442136019-21780ecad995?w=670&h=208&fit=crop"

      def default
        render_component(href: "#", src: SRC, alt: "Abstract render") do |card|
          card.with_eyebrow { "Product update" }
          card.with_title { "North" }
          card.with_description { "Secure AI agents, search, and generative AI in one place." }
        end
      end

      def warm_surface
        render_component(href: "#", background_color: "light-dark(#f0eee9, var(--card))", src: SRC,
                         image_class: "h-[240px] sm:h-[300px]", entrance: false) do |card|
          card.with_eyebrow { "Product update" }
          card.with_title { "North" }
          card.with_footer_label { "Open North" }
        end
      end

      def plain_block
        render_component do |card|
          card.with_title { "Not a link" }
          card.with_description { "No image, and the card is a plain block." }
        end
      end
    end
  end
end

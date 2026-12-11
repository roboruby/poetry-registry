# frozen_string_literal: true

module Community
  module CultUiShadowCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "flex h-80 w-56 flex-col bg-card") do |card|
          card.with_footer { "Issue 12" }
          card.pixel_gradient(class: "h-32")
        end
      end

      def without_bevel
        render_component(class: "h-40 w-56 bg-muted", bevel: false) do |card|
          card.with_backdrop(class: "inset-0 bg-linear-to-b from-transparent to-card")
          card.with_vertical_text(class: "top-4 right-4 text-xs") { "Built for teams" }
        end
      end
    end
  end
end

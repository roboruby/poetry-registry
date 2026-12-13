# frozen_string_literal: true

module Community
  module LiquidGlassBadge
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "New" }
      def coloured = render_component(dot_class: "bg-[#c4b5fd]", class: "w-[72px] bg-[oklch(54.1%_0.281_293.009)] text-white") { "Popular" }
      def clear = render_component(tint: 0.35, speed: 0.25, class: "w-24") { "Sold out" }
    end
  end
end

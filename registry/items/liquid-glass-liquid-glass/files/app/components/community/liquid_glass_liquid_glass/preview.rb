# frozen_string_literal: true

module Community
  module LiquidGlassLiquidGlass
    class Preview < Poetry::Core::Preview::Base
      PILL = "inline-flex h-12 items-center px-6 font-semibold"

      def default = render_component(class: PILL) { "Clear glass" }
      def clear = render_component(tint: 0, class: PILL) { "No tint" }
      def frosted = render_component(blur: 8, class: PILL) { "Frosted" }
      def tinted = render_component(material: :tinted, class: "#{PILL} bg-primary text-primary-foreground") { "Tinted" }
      def card = render_component(swell: false, class: "block w-64 rounded-3xl p-6") { "A card of glass" }
      def disabled = render_component(disabled: true, class: PILL) { "The CSS look" }
    end
  end
end

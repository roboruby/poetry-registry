# frozen_string_literal: true

module Community
  module LiquidGlassCard
    class Preview < Poetry::Core::Preview::Base
      CARD = "w-64 p-5"

      def default = render_component(class: CARD) { "Wednesday" }
      def live = render_component(live: true, class: "size-44 p-4") { "Cloudy" }
      def clearer = render_component(blur: 0, tint: 0.3, class: CARD) { "Clearer glass" }
      def tinted = render_component(material: :tinted, class: "#{CARD} bg-primary text-primary-foreground") { "Tinted" }
      def own_corners = render_component(class: "#{CARD} rounded-xl") { "Own corners" }
    end
  end
end

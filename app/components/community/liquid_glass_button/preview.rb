# frozen_string_literal: true

module Community
  module LiquidGlassButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Clear glass" }
      def no_tint = render_component(tint: 0) { "No tint" }
      def tinted = render_component(material: :tinted, class: "bg-primary text-primary-foreground") { "Save" }
      def small = render_component(size: :sm) { "Small" }
      def extra_large = render_component(size: :xl, icon: :play, icon_position: :start) { "Play" }
      def icon_end = render_component(icon: :"arrow-right") { "Next" }
      def icon_only = render_component(icon: :plus, label: "Add", class: "w-10 px-0")
      def link = render_component(href: "https://example.com") { "Visit" }
      def stays_put = render_component(pull: false) { "Stays put" }
      def quick = render_component(tempo: :quick) { "Quick" }
      def disabled = render_component(disabled: true) { "Disabled" }
      def loading = render_component(material: :tinted, loading: true, class: "bg-primary text-primary-foreground") { "Saving" }
    end
  end
end

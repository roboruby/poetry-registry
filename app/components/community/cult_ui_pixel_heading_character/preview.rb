# frozen_string_literal: true

module Community
  module CultUiPixelHeadingCharacter
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Pixel Fonts", class: "text-5xl tracking-tight")
      end

      def wave
        render_component(text: "Pixel Fonts", mode: :wave, auto_play: true, show_label: true, cycle_interval: 340,
                         stagger_delay: 200, class: "text-5xl tracking-tight")
      end

      def uniform
        render_component(mode: :uniform, default_font_index: 3, show_label: true, heading_level: :h2,
                         class: "text-4xl") { "Classic single-font cycle" }
      end

      def prefix_and_isolate
        render_component(text: "expanded", prefix: "Shadcn,", prefix_font: :grid, isolate: { "x" => "sans", "h" => "mono" },
                         mode: :random, class: "text-5xl tracking-tight")
      end
    end
  end
end

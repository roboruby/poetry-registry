# frozen_string_literal: true

module Community
  module CultUiGridBeam
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "h-72 rounded-xl border bg-card/40")
      end

      def ocean_following_the_page
        render_component(color_variant: :ocean, theme: :auto, rows: 2, cols: 3, duration: 4.2, strength: 0.85,
                         class: "h-56 rounded-xl border bg-card/40")
      end

      def with_content
        render_component(color_variant: :sunset, theme: :auto, breathe: false,
                         class: "flex h-56 items-center justify-center rounded-xl border") { "Content above the beams" }
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module CultUiFlutedGlass
    class Preview < Poetry::Core::Preview::Base
      FLOWERS = "https://paper.design/flowers.webp"

      def default
        render_component(src: FLOWERS, class: "rounded-2xl")
      end

      def folds
        render_component(src: FLOWERS, alt: "Orange flowers against a pale sky", class: "rounded-2xl",
                         **Component::PRESETS[:folds])
      end

      def contained
        render_component(src: FLOWERS, fit: :contain, angle: 45, shape: :zigzag, distortion_shape: :lens,
                         color_back: "var(--muted)", class: "rounded-2xl")
      end
    end
  end
end

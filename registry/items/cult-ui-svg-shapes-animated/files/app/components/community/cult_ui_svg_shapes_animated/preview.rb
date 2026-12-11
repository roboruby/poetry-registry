# frozen_string_literal: true

module Community
  module CultUiSvgShapesAnimated
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def flower_of_life = render_component(shape: :flower_of_life)
      def golden_spiral = render_component(shape: :golden_spiral)
      def flipped = render_component(shape: :pennant, flip: :both)
      def recoloured = render_component(shape: :squircle, class: "text-primary")
    end
  end
end

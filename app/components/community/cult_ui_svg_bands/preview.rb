# frozen_string_literal: true

module Community
  module CultUiSvgBands
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def castle_wall = render_component(shape: :castle_wall_band)
      def zigzag = render_component(shape: :zigzag_sawtooth_band, teeth: 8)
      def bottom_trim = render_component(shape: :top_band_steep_both, flip: :vertical)
      def custom = render_component(path: Shapes.castle_wall_band_path(6), view_box: "0 0 2400 180")
    end
  end
end

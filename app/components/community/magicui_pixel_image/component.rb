# frozen_string_literal: true

module Community
  module MagicuiPixelImage
    # An image cut into a grid of tiles that fade in at staggered moments,
    # then turn from grayscale to color. Every tile is server-rendered in
    # its finished state; two CSS keyframes play the reveal on load and
    # stop under reduced motion, leaving the full-color image.
    #
    # Adapted from Magic UI's pixel-image (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original draws random
    # delays in the browser; here each tile's delay is a fixed spread of its
    # index, so a Turbo morph re-renders the same markup.
    #
    # @example A preset grid
    #   <%= magicui_pixel_image(src: "/photo.jpg", grid: "8x8") %>
    class Component < Poetry::Core::Component
      helper :magicui_pixel_image

      AGENT_RULES = [
        "src: is required and is never bundled; pass a URL or an asset path.",
        "grid: takes a preset name; custom_rows: and custom_cols: (1 to 16 each) override it when both are valid."
      ].freeze

      GRIDS = {
        "6x4" => [ 4, 6 ], "8x8" => [ 8, 8 ], "8x3" => [ 3, 8 ], "4x6" => [ 6, 4 ], "3x8" => [ 8, 3 ]
      }.freeze

      option :src, :string, doc: "The image URL."
      option :alt, :string, default: "", doc: "What the image shows, for screen readers."
      option :grid, :string, default: "6x4", doc: "Preset grid: 6x4, 8x8, 8x3, 4x6 or 3x8 (columns x rows)."
      option :custom_rows, :integer, default: nil, doc: "Custom row count, 1 to 16."
      option :custom_cols, :integer, default: nil, doc: "Custom column count, 1 to 16."
      option :grayscale_animation, :boolean, default: true, doc: "Start grayscale and turn to color."
      option :pixel_fade_in_duration, :integer, default: 1000, doc: "Each tile's fade-in, in ms."
      option :max_animation_delay, :integer, default: 1200, doc: "The latest a tile starts, in ms."
      option :color_reveal_delay, :integer, default: 1300, doc: "When the grayscale lifts, in ms."

      part "magicui-pixel-image", "The square frame"
      part "magicui-pixel-image-tile", "One clipped tile holding a copy of the image"
      part "magicui-pixel-image-img", "The image inside a tile"

      def root_attributes
        super("role" => "img", "aria-label" => alt.to_s)
      end

      def rows = dimensions.first

      def cols = dimensions.last

      # [row, col, delay_ms] per tile.
      def tiles
        (0...(rows * cols)).map do |i|
          [ i / cols, i % cols, (((i * 2654435761) % 1000) / 1000.0 * max_animation_delay).round ]
        end
      end

      def tile_style(row, col, delay)
        x0, x1 = [ col, col + 1 ].map { |c| pct(c * 100.0 / cols) }
        y0, y1 = [ row, row + 1 ].map { |r| pct(r * 100.0 / rows) }
        "clip-path: polygon(#{x0} #{y0}, #{x1} #{y0}, #{x1} #{y1}, #{x0} #{y1}); " \
          "animation-delay: #{delay}ms; animation-duration: #{pixel_fade_in_duration}ms"
      end

      def image_style
        return nil unless grayscale_animation

        "animation-delay: #{color_reveal_delay}ms; animation-duration: #{pixel_fade_in_duration}ms"
      end

      private

      def dimensions
        @dimensions ||= if valid?(custom_rows) && valid?(custom_cols)
          [ custom_rows, custom_cols ]
        else
          GRIDS.fetch(grid, GRIDS["6x4"])
        end
      end

      def valid?(n) = n.is_a?(Integer) && n.between?(1, 16)

      def pct(n) = "#{n.round(4)}%"
    end
  end
end

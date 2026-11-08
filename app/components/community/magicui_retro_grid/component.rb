# frozen_string_literal: true

module Community
  module MagicuiRetroGrid
    # A grid floor laid in perspective and tilted away from the viewer,
    # scrolling slowly toward them and fading into the page background at
    # the horizon. Decoration only: hidden from assistive technology and
    # never catching the pointer. Static markup and a CSS keyframe; under
    # reduced motion the floor holds still.
    #
    # Adapted from Magic UI's retro-grid (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original paints the
    # floor with a WebGL shader once it mounts and server-renders a CSS
    # grid until then; this port keeps that CSS grid as the whole effect.
    #
    # @example Behind a hero title
    #   <div class="relative h-96 overflow-hidden">
    #     <%= magicui_retro_grid %>
    #     <h2 class="relative z-10">Retro Grid</h2>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_retro_grid

      AGENT_RULES = [
        "Decoration: place it inside a relative, overflow-hidden element; it fills that box behind the content, which needs relative or z-10 to sit above it.",
        "light_line_color: and dark_line_color: take any CSS color; leave them to follow the theme."
      ].freeze

      COLOR = /\A[^;{}<>"]+\z/

      option :angle, :float, default: 65, doc: "How far the floor tilts away, in degrees (1 to 89)."
      option :cell_size, :float, default: 60, doc: "A grid square's side, in pixels."
      option :opacity, :float, default: 0.5, doc: "The whole layer's opacity, 0 to 1."
      option :light_line_color, :string, default: "var(--muted-foreground)", doc: "The line color in light mode, any CSS color."
      option :dark_line_color, :string, default: "var(--muted-foreground)", doc: "The line color in dark mode, any CSS color."

      validates :cell_size, numericality: { greater_than: 0 }
      validates :opacity, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :light_line_color, :dark_line_color, format: { with: COLOR }

      part "magicui-retro-grid", "The absolute, clipped, non-interactive root filling its parent"
      part "magicui-retro-grid-projection", "The layer that sets the perspective"
      part "magicui-retro-grid-plane", "The layer tilted away by angle:"
      part "magicui-retro-grid-lines", "The oversized grid that scrolls toward the viewer"
      part "magicui-retro-grid-fade", "The gradient that fades the floor into the background at the top"

      def root_attributes
        super("aria-hidden" => "true", "style" => root_style)
      end

      private

      def root_style
        "opacity: #{number(opacity)}; --magicui-retro-grid-cell: #{number(cell_size)}px; " \
          "--magicui-retro-grid-light: #{light_line_color}; --magicui-retro-grid-dark: #{dark_line_color};"
      end

      def plane_style = "transform: rotateX(#{number(angle.clamp(1, 89))}deg);"

      def number(value) = format("%g", value.to_f.round(4))
    end
  end
end

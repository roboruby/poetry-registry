# frozen_string_literal: true

module Community
  module MagicuiFlickeringGrid
    # A field of small squares that flicker, drawn on a canvas that fills
    # its box. Each square holds a random opacity up to max_opacity and,
    # a few times a second, takes a new one. Decoration only: aria-hidden
    # and out of pointer events. The canvas is drawn by a Stimulus
    # controller through poetry-motion's canvas pattern, so it is sized to
    # its box at the device pixel ratio, redrawn when the box changes
    # size, paused off screen and in hidden tabs, and one still frame
    # under reduced motion. The squares take the text color.
    #
    # Adapted from Magic UI's flickering-grid (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Behind a card, faded toward the middle
    #   <div class="relative h-64 overflow-hidden rounded-lg border">
    #     <%= magicui_flickering_grid(square_size: 4, grid_gap: 6, max_opacity: 0.5,
    #           class: "[mask-image:radial-gradient(300px_circle_at_center,white,transparent)]") %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_flickering_grid

      AGENT_RULES = [
        "Decoration: it fills the width and height of its parent, so give the parent a size, and position: relative if the content sits over it.",
        "The squares take the text color; set it with a text-* class or color:. Shape it with class: (a mask-image fade, inset, height)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-flickering-grid" do
            register
            value :square_size
            value :grid_gap
            value :flicker_chance
            value :max_opacity
          end
        end
        on :canvas do
          controller :"community--magicui-flickering-grid" do
            target :canvas
          end
        end
      end

      option :square_size, :float, default: 4, doc: "A square's side, in pixels."
      option :grid_gap, :float, default: 6, doc: "The gap between squares, in pixels."
      option :flicker_chance, :float, default: 0.3, doc: "How likely a square is to change in a second, from 0 to 1 and beyond."
      option :max_opacity, :float, default: 0.3, doc: "The most opaque a square gets, from 0 to 1."
      option :color, :string, doc: "Any CSS color for the squares; the text color when left out."
      option :width, :integer, doc: "A fixed width in pixels; the parent's width when left out."
      option :height, :integer, doc: "A fixed height in pixels; the parent's height when left out."

      validates :square_size, numericality: { greater_than: 0 }
      validates :grid_gap, :flicker_chance, numericality: { greater_than_or_equal_to: 0 }
      validates :max_opacity, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

      part "magicui-flickering-grid", "The region the canvas fills"
      part "magicui-flickering-grid-canvas", "The aria-hidden canvas the squares are drawn on"

      # The root: decoration, hidden from assistive technology.
      def root_attributes
        super("aria-hidden" => "true", "style" => root_style)
      end

      private

      def root_style
        [ ("color: #{color}" if color.present?),
          ("width: #{width}px" if width),
          ("height: #{height}px" if height) ].compact.join("; ").presence
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiGlyphMatrix
    # An animated grid of subtly shifting glyphs drawn on a canvas that
    # fills its box. Each cell holds a random glyph at a random low
    # opacity; every interval a share of the cells (mutation_rate) take a
    # new glyph and opacity, and the rows fade toward the bottom by
    # fade_bottom. Decoration only: aria-hidden and out of pointer events.
    # The canvas is drawn by a Stimulus controller through poetry-motion's
    # canvas pattern, so it is sized to its box at the device pixel ratio,
    # redrawn when the box changes size, paused off screen and in hidden
    # tabs, and one still frame under reduced motion. The glyphs take the
    # text color, so they follow the theme.
    #
    # Adapted from Magic UI's glyph-matrix (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Behind a hero, faded toward the bottom
    #   <div class="relative h-64 overflow-hidden rounded-lg border">
    #     <%= magicui_glyph_matrix(fade_bottom: 0.8, class: "absolute inset-0") %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_glyph_matrix

      DEFAULT_GLYPHS = "01·•+*/\\<>="

      AGENT_RULES = [
        "Decoration: it fills the width and height of its parent, so give the parent a size, and position: relative if the content sits over it.",
        "The glyphs take the text color; set it with a text-* class or color:. Shape it with class: (a mask-image fade, inset, height)."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-glyph-matrix" do
            register
            value :glyphs
            value :cell_size
            value :mutation_rate
            value :interval
            value :fade_bottom
          end
        end
        on :canvas do
          controller :"community--magicui-glyph-matrix" do
            target :canvas
          end
        end
      end

      option :glyphs, :string, default: DEFAULT_GLYPHS, doc: "The characters each cell picks from."
      option :cell_size, :float, default: 14, doc: "A cell's side in pixels; the font is two pixels smaller."
      option :mutation_rate, :float, default: 0.04, doc: "The share of cells, from 0 to 1, that change each tick."
      option :interval, :float, default: 90, doc: "Milliseconds between ticks."
      option :fade_bottom, :float, default: 0.6, doc: "How far the glyphs fade toward the bottom, from 0 (not at all) to 1."
      option :color, :string, doc: "Any CSS color for the glyphs; the muted text color when left out."

      validates :glyphs, presence: true
      validates :cell_size, :interval, numericality: { greater_than: 0 }
      validates :mutation_rate, :fade_bottom, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

      part "magicui-glyph-matrix", "The region the canvas fills"
      part "magicui-glyph-matrix-canvas", "The aria-hidden canvas the glyphs are drawn on"

      # The root: decoration, hidden from assistive technology.
      def root_attributes
        super("aria-hidden" => "true", "style" => color.present? ? "color: #{color}" : nil)
      end
    end
  end
end

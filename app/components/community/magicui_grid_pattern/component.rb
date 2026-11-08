# frozen_string_literal: true

module Community
  module MagicuiGridPattern
    # A grid of thin lines drawn as an SVG pattern over its positioned
    # parent, with optional filled squares at chosen cells. Decoration only,
    # aria-hidden and out of pointer events. Static: all server markup.
    #
    # Adapted from Magic UI's grid-pattern (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Behind a section, faded toward the edges
    #   <div class="relative h-96 overflow-hidden">
    #     <%= magicui_grid_pattern(squares: [[4, 4], [5, 1]], class: "[mask-image:radial-gradient(400px_circle_at_center,white,transparent)]") %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_grid_pattern

      AGENT_RULES = [
        "Decoration: place it inside a relative, overflow-hidden element; it fills that box behind the content, which needs relative or z-10 to sit above it.",
        "Shape it with class: (a mask-image fade, a skew); the lines take stroke-* and the squares take fill-*."
      ].freeze

      option :width, :float, default: 40, doc: "A grid cell's width, in pixels."
      option :height, :float, default: 40, doc: "A grid cell's height, in pixels."
      option :x, :float, default: -1, doc: "The grid's horizontal offset, in pixels."
      option :y, :float, default: -1, doc: "The grid's vertical offset, in pixels."
      option :stroke_dasharray, :string, default: "0", doc: "The dash and gap length of the grid lines; 0 draws them solid."
      option :squares, ActiveModel::Type::Value.new, default: nil, doc: "Cells to fill, as [column, row] pairs."

      validates :width, :height, numericality: { greater_than: 0 }

      part "magicui-grid-pattern", "The aria-hidden svg filling its positioned parent: the grid and the squares"
      part "magicui-grid-pattern-square", "One filled cell"

      def root_attributes
        super("aria-hidden" => "true")
      end

      private

      def pattern_id
        @pattern_id ||= "#{poetry_instance_id("magicui-grid-pattern")}-grid"
      end

      def pattern_attributes
        { "id" => pattern_id, "width" => number(width), "height" => number(height),
          "patternUnits" => "userSpaceOnUse", "x" => number(x), "y" => number(y) }
      end

      def line_path = "M.5 #{number(height)}V.5H#{number(width)}"

      def cells = Array(squares).map { |column, row| [ column.to_f, row.to_f ] }

      def square_attributes((column, row))
        element_attributes(:square, { "width" => number(width - 1), "height" => number(height - 1),
                                      "x" => number((column * width) + 1), "y" => number((row * height) + 1),
                                      "stroke-width" => "0" })
      end

      def number(value) = format("%g", value.to_f.round(4))
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiInteractiveGridPattern
    # A grid of SVG squares drawn as a background. Each square fills while
    # the pointer is over it and fades back slowly afterwards, done in CSS
    # alone so the server renders the whole finished grid.
    #
    # Adapted from Magic UI's interactive-grid-pattern (MIT, Copyright (c)
    # Magic UI), https://github.com/magicuidesign/magicui.
    #
    # @example A hero background
    #   <div class="relative h-96 overflow-hidden">
    #     <%= magicui_interactive_grid_pattern(squares: [24, 12]) %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_interactive_grid_pattern

      AGENT_RULES = [
        "The pattern is absolutely positioned: put it in a relative, overflow-hidden parent and place content above it.",
        "squares: is [columns, rows]; every square is a rect, so keep the count modest."
      ].freeze

      option :width, :integer, default: 40, doc: "Width of each square in pixels."
      option :height, :integer, default: 40, doc: "Height of each square in pixels."
      option :squares, ActiveModel::Type::Value.new, default: [ 24, 24 ], doc: "[columns, rows] of squares."
      option :squares_class, :string, doc: "Extra classes for every square."

      part "magicui-interactive-grid-pattern", "The SVG root"
      part "magicui-interactive-grid-pattern-square", "One grid square"

      private

      def columns = squares[0].to_i

      def rows = squares[1].to_i

      def cells
        Array.new(columns * rows) { |i| [ (i % columns) * width, (i / columns) * height ] }
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiStripedPattern
    # A tiled pattern of diagonal hairlines drawn as one SVG that fills its
    # positioned parent. The lines take the current text color, so a text
    # utility class tints them. Decorative: hidden from assistive technology
    # and transparent to the pointer.
    #
    # Adapted from Magic UI's striped-pattern (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Stripes behind a card
    #   <div class="relative h-48 overflow-hidden rounded-lg border">
    #     <%= magicui_striped_pattern(direction: :right, class: "text-muted-foreground/40") %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_striped_pattern

      AGENT_RULES = [
        "Place it inside a parent with position relative (and overflow-hidden for rounded corners); it fills the parent.",
        "Tint it with a text color class; width: and height: set the tile size in pixels."
      ].freeze

      option :direction, :string, default: "left", doc: "Which way the stripes lean: left or right."
      option :width, :integer, default: 10, doc: "The tile's width, in pixels."
      option :height, :integer, default: 10, doc: "The tile's height, in pixels."

      validates :direction, inclusion: { in: %w[left right] }
      validates :width, :height, numericality: { greater_than: 0 }

      part "magicui-striped-pattern", "The SVG that fills its parent"

      private

      def pattern_id = @pattern_id ||= poetry_instance_id("magicui-striped-pattern")

      # [x1, y1, x2, y2] for the three lines that tile seamlessly.
      def lines
        if direction == "left"
          [ [ 0, height, width, 0 ], [ -width, height, 0, 0 ], [ width, height, width * 2, 0 ] ]
        else
          [ [ 0, 0, width, height ], [ -width, 0, 0, height ], [ width, 0, width * 2, height ] ]
        end
      end
    end
  end
end

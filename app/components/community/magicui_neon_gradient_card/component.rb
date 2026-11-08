# frozen_string_literal: true

module Community
  module MagicuiNeonGradientCard
    # A card wrapped in a glowing neon gradient border: a sharp gradient ring
    # and a blurred copy of it behind the card, both drifting between two
    # colours. Pure server markup and CSS, no script; the glow's blur follows
    # the card's width through a container query unit, where the original
    # measured it in JavaScript.
    #
    # Adapted from Magic UI's neon-gradient-card (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A neon card
    #   <%= magicui_neon_gradient_card(class: "max-w-sm") { "Hello" } %>
    class Component < Poetry::Core::Component
      helper :magicui_neon_gradient_card

      AGENT_RULES = [
        "Wrap the card's content in the block; the card fills its parent's width, give it max-w-* and min-h-* through class:.",
        "first_color: and second_color: take any CSS colour; border_size: and border_radius: are pixels."
      ].freeze

      option :border_size, :integer, default: 2, doc: "Width of the neon border, in pixels."
      option :border_radius, :integer, default: 20, doc: "Outer corner radius, in pixels."
      option :first_color, :string, default: "var(--chart-1)", doc: "Gradient's first colour, any CSS colour."
      option :second_color, :string, default: "var(--chart-4)", doc: "Gradient's second colour, any CSS colour."

      part "magicui-neon-gradient-card", "The root carrying the size, radius and colours"
      part "magicui-neon-gradient-card-content", "The card face; its ::before is the ring, its ::after the glow"

      def root_attributes
        super("style" => root_style)
      end

      private

      def root_style
        "--border-size: #{border_size}px; --border-radius: #{border_radius}px; " \
          "--card-content-radius: #{[ border_radius - border_size, 0 ].max}px; " \
          "--neon-first-color: #{first_color}; --neon-second-color: #{second_color}"
      end
    end
  end
end

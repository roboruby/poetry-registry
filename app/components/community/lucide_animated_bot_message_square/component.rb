# frozen_string_literal: true

module Community
  module LucideAnimatedBotMessageSquare
    # Lucide's bot-message-square icon whose bubble bobs, pulses and blinks while hovered. The server renders the icon at rest; the
    # motion is CSS keyframes from this item's stylesheet and holds still
    # under reduced motion.
    #
    # Adapted from lucide-animated/bot-message-square (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants; here they are CSS keyframes.
    #
    # @example On its own hover
    #   <%= lucide_animated_bot_message_square %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_bot_message_square(size: 16, trigger: :host) %> Ask the bot
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_bot_message_square

      TRIGGERS = %i[self host].freeze

      AGENT_RULES = [
        "A decorative icon: it is aria-hidden, so the link or button around it carries the words.",
        "trigger: :self animates on its own hover; :host animates while the nearest data-lucide-animated-host " \
        "element is hovered or focused; data-animate=\"true\" set by a script starts it."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in pixels."
      option :stroke_width, :float, default: 2, doc: "The stroke width in the 24-unit viewBox."
      option :trigger, :symbol, default: :self,
                                doc: "What starts the animation: :self its own hover, :host the nearest " \
                                     "data-lucide-animated-host element's hover or focus."

      validates :trigger, inclusion: { in: TRIGGERS }

    part "lucide-animated-bot-message-square", "The inline root holding the icon"
    part "lucide-animated-bot-message-square-icon", "The svg: tilts, bobs and pulses once"
    part "lucide-animated-bot-message-square-bubble", "The speech bubble: pulses twice"
    part "lucide-animated-bot-message-square-eye-left", "The left eye: blinks"
    part "lucide-animated-bot-message-square-eye-right", "The right eye: blinks 0.1s later"
    part "lucide-animated-bot-message-square-dot-1", "Typing dot 1: pulses forever"
    part "lucide-animated-bot-message-square-dot-2", "Typing dot 2: pulses forever"
    part "lucide-animated-bot-message-square-dot-3", "Typing dot 3: pulses forever"

      # The stroke width as the SVG attribute: 2, not 2.0.
      def stroke_width_attribute
        width = stroke_width.to_f
        width == width.round ? width.round : width
      end

      # The root: which trigger starts the animation.
      def root_attributes
        super("data-trigger" => trigger)
      end
    end
  end
end

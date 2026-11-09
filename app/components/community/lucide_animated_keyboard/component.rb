# frozen_string_literal: true

module Community
  module LucideAnimatedKeyboard
    # Lucide's keyboard icon whose keys flicker: hovered, each of the eight key
    # marks dims to a fifth of its opacity and back, then does it once more in
    # reverse, each starting a little later than the one before. The server
    # renders the icon at rest; the motion is CSS keyframes from this item's
    # stylesheet and holds still under reduced motion.
    #
    # Adapted from lucide-animated/keyboard (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react controls.
    #
    # @example On its own hover
    #   <%= lucide_animated_keyboard %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_keyboard(size: 16, trigger: :host) %> Show shortcuts
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_keyboard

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

      part "lucide-animated-keyboard", "The inline root holding the icon"
      part "lucide-animated-keyboard-key1", "Key 1: dims and returns"
      part "lucide-animated-keyboard-key2", "Key 2: dims and returns"
      part "lucide-animated-keyboard-key3", "Key 3: dims and returns"
      part "lucide-animated-keyboard-key4", "Key 4: dims and returns"
      part "lucide-animated-keyboard-key5", "Key 5: dims and returns"
      part "lucide-animated-keyboard-key6", "Key 6: dims and returns"
      part "lucide-animated-keyboard-key7", "Key 7: dims and returns"
      part "lucide-animated-keyboard-key8", "Key 8: dims and returns"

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

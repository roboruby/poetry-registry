# frozen_string_literal: true

module Community
  module LucideAnimatedPartyPopper
    # Lucide's party-popper icon that pops: hovered, the cone kicks back, the
    # four dots and three streamers burst out from the cone, growing and
    # fading in. It plays once per hover and ends at rest.
    # The server renders the icon at rest; the motion is CSS keyframes from
    # this item's stylesheet and holds still under reduced motion.
    #
    # Adapted from lucide-animated/party-popper (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons. The original drives the
    # paths with motion/react variants; these are the same keyframes in CSS.
    #
    # @example On its own hover
    #   <%= lucide_animated_party_popper %>
    # @example Driven by the button around it
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_party_popper(size: 20, trigger: :host) %> Celebrate
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_party_popper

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

      part "lucide-animated-party-popper", "The inline root holding the icon"
      part "lucide-animated-party-popper-cone-1", "The cone's outer edge: kicks back and settles"
      part "lucide-animated-party-popper-cone-2", "The cone's body: kicks back and settles"
      part "lucide-animated-party-popper-dot-1", "A confetti dot: bursts out"
      part "lucide-animated-party-popper-dot-2", "A confetti dot: bursts out"
      part "lucide-animated-party-popper-dot-3", "A confetti dot: bursts out"
      part "lucide-animated-party-popper-dot-4", "A confetti dot: bursts out"
      part "lucide-animated-party-popper-streamer-1", "A streamer: draws and bursts out"
      part "lucide-animated-party-popper-streamer-2", "A streamer: draws and bursts out"
      part "lucide-animated-party-popper-streamer-3", "A streamer: draws and bursts out"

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

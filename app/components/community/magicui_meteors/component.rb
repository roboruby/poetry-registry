# frozen_string_literal: true

module Community
  module MagicuiMeteors
    # A meteor shower: small heads with fading tails fall diagonally across
    # the nearest positioned ancestor. Each streak's position, delay and
    # duration are drawn on the server from a seed, so a render is stable
    # across Turbo morphs. Under reduced motion the streaks stay hidden.
    #
    # Adapted from Magic UI's meteors (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original draws its
    # positions in the browser from the window width; here the left offset
    # is a percentage of the parent, drawn on the server.
    #
    # @example Inside a box
    #   <div class="relative h-64 overflow-hidden"><%= magicui_meteors(number: 20) %></div>
    class Component < Poetry::Core::Component
      helper :magicui_meteors

      AGENT_RULES = [
        "Decoration only: place it inside a relatively positioned box; it fills that box and ignores pointer events.",
        "Colors follow the theme; pass class: to change the streak color."
      ].freeze

      option :number, :integer, default: 20, doc: "How many meteors."
      option :min_delay, :float, default: 0.2, doc: "Shortest start delay, seconds."
      option :max_delay, :float, default: 1.2, doc: "Longest start delay, seconds."
      option :min_duration, :integer, default: 2, doc: "Shortest fall, seconds."
      option :max_duration, :integer, default: 10, doc: "Longest fall, seconds."
      option :angle, :integer, default: 215, doc: "Fall angle in degrees."
      option :seed, :integer, default: 1, doc: "Seed for the placement, so renders are stable."

      part "magicui-meteors", "The overlay that holds the streaks"
      part "magicui-meteors-meteor", "One meteor head"
      part "magicui-meteors-tail", "The fading tail of a meteor"

      # One style string per meteor.
      def meteor_styles
        rng = Random.new(seed)
        Array.new(number) do
          left = rng.rand * 100
          delay = rng.rand * (max_delay - min_delay) + min_delay
          duration = (rng.rand * (max_duration - min_duration) + min_duration).floor
          "--angle:#{-angle}deg;top:-5%;left:#{left.round(2)}%;animation-delay:#{delay.round(2)}s;animation-duration:#{duration}s"
        end
      end

      def root_attributes
        super("aria-hidden" => "true")
      end
    end
  end
end

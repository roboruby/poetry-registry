# frozen_string_literal: true

module Community
  module MagicuiBorderBeam
    # An animated beam of light that travels along the border of its
    # container. A masked overlay shows only the border ring; a gradient dot
    # rides a CSS offset-path around it. Decorative and inert to pointers.
    #
    # Adapted from Magic UI's border-beam (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Inside a rounded card
    #   <div class="relative rounded-xl border"><%= magicui_border_beam(size: 120) %></div>
    class Component < Poetry::Core::Component
      helper :magicui_border_beam

      AGENT_RULES = [
        "Place inside a relatively positioned container with rounded corners; the beam follows the container's radius.",
        "size: is the beam's length in px, duration: and delay: are seconds, border_width: is px; initial_offset: is 0 to 100."
      ].freeze

      option :size, :integer, default: 50, doc: "Beam size in px."
      option :duration, :float, default: 6, doc: "Seconds per lap."
      option :delay, :float, default: 0, doc: "Seconds the animation starts ahead by."
      option :color_from, :string, default: "var(--chart-1)", doc: "Gradient head color, any CSS color."
      option :color_to, :string, default: "var(--chart-4)", doc: "Gradient middle color, any CSS color."
      option :reverse, :boolean, default: false, doc: "Travel the opposite way."
      option :initial_offset, :float, default: 0, doc: "Start position, 0 to 100."
      option :border_width, :float, default: 1, doc: "Ring width in px."

      part "magicui-border-beam", "The masked ring overlay"
      part "magicui-border-beam-dot", "The traveling gradient"

      private

      def ring_style = "--border-beam-width: #{border_width}px"

      def dot_style
        from, to = reverse ? [ 100 - initial_offset, -initial_offset ] : [ initial_offset, 100 + initial_offset ]
        "width: #{size}px; offset-path: rect(0 auto auto 0 round #{size}px); " \
          "--color-from: #{color_from}; --color-to: #{color_to}; " \
          "--beam-from: #{from}%; --beam-to: #{to}%; --beam-duration: #{duration}s; --beam-delay: -#{delay}s"
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiWarpBackground
    # A box with a time-warp tunnel behind its content: four grid walls
    # folded into a perspective box, each carrying a few coloured beams that
    # race from the far end toward the viewer. The walls, beam positions,
    # hues, lengths and delays are drawn on the server from a seed, so a
    # render is stable across Turbo morphs; the race is a CSS keyframe, and
    # under reduced motion the beams are hidden while the grid stays.
    #
    # Adapted from Magic UI's warp-background (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original draws its
    # random values in the browser and animates the beams with a motion
    # library; here a seed and a keyframe do the same.
    #
    # @example Behind a card
    #   <%= magicui_warp_background { poetry_card { "Hello" } } %>
    class Component < Poetry::Core::Component
      helper :magicui_warp_background

      AGENT_RULES = [
        "Wrap the foreground content in the block; the tunnel is decoration behind it and ignores pointer events.",
        "The root carries p-20 like the original; pass class: to change the padding and size, and seed: for another beam layout."
      ].freeze

      SIDES = %i[top bottom left right].freeze

      option :perspective, :integer, default: 100, doc: "The tunnel's perspective, in pixels; smaller is deeper."
      option :beams_per_side, :integer, default: 3, doc: "How many beams run on each wall."
      option :beam_size, :integer, default: 5, doc: "A beam's width and the grid cell, as a percent of the wall."
      option :beam_delay_min, :float, default: 0.0, doc: "Shortest start delay, seconds."
      option :beam_delay_max, :float, default: 3.0, doc: "Longest start delay, seconds."
      option :beam_duration, :float, default: 3.0, doc: "How long a beam takes to run the wall, seconds."
      option :grid_color, :string, default: "var(--border)", doc: "The grid lines' colour, any CSS colour."
      option :seed, :integer, default: 1, doc: "Seed for the beams, so renders are stable."

      part "magicui-warp-background", "The bordered root that holds the tunnel and the content"
      part "magicui-warp-background-stage", "The clipped perspective stage behind the content"
      part "magicui-warp-background-side", "One grid wall of the tunnel | states: data-side=top|bottom|left|right"
      part "magicui-warp-background-beam", "One coloured beam running along a wall"
      part "magicui-warp-background-content", "The foreground content"

      # The stage's custom properties.
      def stage_style
        "--perspective: #{perspective}px; --grid-color: #{grid_color}; --beam-size: #{beam_size}%"
      end

      # Each wall with its beams' style strings, drawn from the seed.
      def sides
        rng = Random.new(seed)
        cells = 100 / beam_size
        step = cells.to_f / beams_per_side
        SIDES.map do |side|
          beams = Array.new(beams_per_side) do |i|
            x = (i * step).floor
            delay = rng.rand * (beam_delay_max - beam_delay_min) + beam_delay_min
            hue = rng.rand(360)
            ratio = rng.rand(10) + 1
            "--x: #{x * beam_size}%; --width: #{beam_size}%; --aspect-ratio: #{ratio}; " \
              "--background: linear-gradient(hsl(#{hue} 80% 60%), transparent); " \
              "--delay: #{delay.round(2)}s; --duration: #{beam_duration}s"
          end
          [ side, beams ]
        end
      end
    end
  end
end

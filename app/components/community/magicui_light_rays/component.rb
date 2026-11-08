# frozen_string_literal: true

module Community
  module MagicuiLightRays
    # Soft beams of light hanging from the top edge of the nearest relative
    # container, each swaying a little and fading in and out on its own
    # schedule, over two faint radial glows. Decoration only: hidden from
    # assistive technology and never catching the pointer.
    #
    # Adapted from Magic UI's light-rays (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original draws its rays
    # with Math.random after mount; here a seeded generator lays them out on
    # the server, so the markup is stable across renders and Turbo morphs,
    # and CSS keyframes do the swaying.
    #
    # @example Behind a hero
    #   <div class="relative h-96 overflow-hidden"><%= magicui_light_rays(count: 9) %></div>
    class Component < Poetry::Core::Component
      helper :magicui_light_rays

      AGENT_RULES = [
        "A background effect: put it first inside a relative container and layer the content above it.",
        "color: takes any CSS color, its alpha sets the strength; speed: is seconds per cycle; seed: reshuffles the rays."
      ].freeze

      option :count, :integer, default: 7, doc: "How many rays."
      option :color, :string, default: "color-mix(in oklab, var(--chart-2) 25%, transparent)", doc: "Any CSS color; its alpha sets the strength."
      option :blur, :integer, default: 36, doc: "Blur radius of each ray, in px."
      option :speed, :integer, default: 14, doc: "Seconds per fade cycle."
      option :length, :string, default: "70vh", doc: "Height of each ray, any CSS length."
      option :seed, :integer, default: 7, doc: "Picks the arrangement of rays."

      part "magicui-light-rays", "The absolute, clipped, non-interactive root"
      part "magicui-light-rays-glow", "A faint radial glow behind the rays"
      part "magicui-light-rays-ray", "One swaying beam"

      def root_attributes
        super(
          "aria-hidden" => "true",
          "style" => "--light-rays-color: #{color}; --light-rays-blur: #{blur}px; --light-rays-length: #{length};"
        )
      end

      private

      Ray = Struct.new(:left, :rotate, :width, :swing, :delay, :duration, :intensity) do
        def style
          "--ray-left: #{left.round(2)}%; --ray-width: #{width.round}px; " \
            "--ray-from: #{(rotate - swing).round(2)}deg; --ray-to: #{(rotate + swing).round(2)}deg; " \
            "--ray-intensity: #{intensity.round(2)}; rotate: #{rotate.round(2)}deg; " \
            "animation-duration: #{(duration * 1.1).round(2)}s; animation-delay: -#{(delay % (duration * 1.1)).round(2)}s;"
        end
      end

      # The rays, drawn once from the seed with the original's ranges.
      def rays
        rng = Random.new(seed)
        cycle = [ speed, 0.1 ].max
        Array.new([ count, 0 ].max) do
          Ray.new(8 + rng.rand * 84, -28 + rng.rand * 56, 160 + rng.rand * 160,
                  0.8 + rng.rand * 1.8, rng.rand * cycle, cycle * (0.75 + rng.rand * 0.5),
                  0.6 + rng.rand * 0.5)
        end
      end
    end
  end
end

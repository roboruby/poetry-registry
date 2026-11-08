# frozen_string_literal: true

module Community
  module MotionPrimitivesGlowEffect
    # A blurred, animated wash of color that sits behind its container's
    # content: a conic gradient that turns, radial or linear gradients that
    # step through the colors, or a still gradient. Place it first inside a
    # relatively positioned wrapper and give the content above it
    # `relative`. Decorative and inert to pointers. The motion is CSS from
    # this item's stylesheet and holds still under reduced motion.
    #
    # Adapted from @motion-primitives/glow-effect (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example A glowing card
    #   <div class="relative">
    #     <%= motion_primitives_glow_effect(mode: :static, blur: :medium) %>
    #     <div class="relative rounded-lg bg-card p-4">...</div>
    #   </div>
    class Component < Poetry::Core::Component
      helper :motion_primitives_glow_effect

      MODES = %i[rotate pulse breathe color_shift flow_horizontal static].freeze
      BLURS = %i[softest soft medium strong stronger strongest none].freeze
      DEFAULT_COLORS = [ "var(--chart-1)", "var(--chart-2)", "var(--chart-3)", "var(--chart-4)" ].freeze
      # The stepping modes cycle through at most this many colors.
      CYCLE_MAX = 6

      AGENT_RULES = [
        "Render it first inside a relatively positioned wrapper; the content above it takes `relative` so it paints over the glow.",
        "colors: takes any CSS colors; mode: picks the motion, blur: the softness (or blur_px: for an exact radius)."
      ].freeze

      style :mode, default: :rotate, required: true, variants: MODES,
                   doc: "rotate (a turning conic gradient), pulse, breathe, color_shift, flow_horizontal or static."
      style :blur, default: :medium, required: true, variants: BLURS,
                   doc: "The blur preset: softest, soft, medium, strong, stronger, strongest or none."

      option :colors, ActiveModel::Type::Value.new, default: DEFAULT_COLORS,
                      doc: "CSS colors of the glow, in order. The stepping modes use the first six."
      option :blur_px, :integer, doc: "An exact blur radius in px, in place of the blur: preset."
      option :scale, :float, default: 1.0, doc: "Scale of the glow layer relative to its container."
      option :duration, :float, default: 5.0, doc: "Seconds per turn or per pass through the colors."

      part "motion-primitives-glow-effect", "The blurred gradient layer"

      def root_attributes
        super(
          "aria-hidden" => "true",
          "data-mode" => mode.to_s.tr("_", "-"),
          "data-colors" => cycle_colors.size.clamp(1, CYCLE_MAX).to_s,
          "style" => glow_style
        )
      end

      private

      def palette = Array(colors).map(&:to_s).reject(&:empty?).presence || DEFAULT_COLORS

      def cycle_colors = palette.first(CYCLE_MAX)

      def glow_style
        stops = palette.size == 1 ? [ palette.first, palette.first ] : palette
        vars = cycle_colors.each_with_index.map { |color, index| "--glow-c#{index}: #{color}" }
        vars << "--glow-c1: #{palette.first}" if cycle_colors.size == 1
        vars << "--glow-stops: #{stops.join(", ")}"
        vars << "--glow-scale: #{scale}"
        vars << "--glow-duration: #{duration}s"
        vars << "filter: blur(#{blur_px}px)" if blur_px
        vars.join("; ")
      end
    end
  end
end

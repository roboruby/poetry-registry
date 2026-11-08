# frozen_string_literal: true

module Community
  module MotionPrimitivesTextShimmerWave
    # Text whose letters take turns lifting, leaning and darkening in a wave
    # that sweeps from the first letter to the last, then rests and starts
    # again. Pure CSS: each letter runs one animation of a progress number
    # that this item's stylesheet turns into its offset, scale, turn and
    # colour, delayed by its position. The server renders the text at rest
    # and the motion holds still under reduced motion.
    #
    # Adapted from @motion-primitives/text-shimmer-wave (MIT, Copyright (c)
    # 2024 ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example A waving headline
    #   <%= motion_primitives_text_shimmer_wave(text: "Creating your workspace", duration: 1.5) %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_text_shimmer_wave

      AGENT_RULES = [
        "text: is the real text, read whole by screen readers; the letters are decoration.",
        "Keep it to a short line; spread: above 1 makes several letters move at once."
      ].freeze

      option :text, :string, required: true, doc: "The text to animate."
      option :as, :symbol, default: :p, doc: "The element: div, h1 to h6, p or span."
      option :duration, :float, default: 1.0, doc: "Seconds each letter takes to wave."
      option :z_distance, :float, default: 10, doc: "How far a letter lifts toward the viewer, in px."
      option :x_distance, :float, default: 2, doc: "How far a letter moves right, in px."
      option :y_distance, :float, default: -2, doc: "How far a letter moves down (negative is up), in px."
      option :spread, :float, default: 1.0, doc: "How many letters wave at once; higher is a tighter wave."
      option :scale_distance, :float, default: 1.1, doc: "Peak scale of a letter."
      option :rotate_y_distance, :float, default: 10, doc: "Peak turn of a letter around its vertical axis, in degrees."

      part "motion-primitives-text-shimmer-wave", "The text element"
      part "motion-primitives-text-shimmer-wave-char", "One letter, the element that waves"

      def root_attributes
        super(
          "style" => [
            "--tsw-ratio: #{ratio.round(4)}",
            "--tsw-cycle: #{cycle.round(3)}s",
            "--tsw-z: #{z_distance}px",
            "--tsw-x: #{x_distance}px",
            "--tsw-y: #{y_distance}px",
            "--tsw-scale: #{scale_distance}",
            "--tsw-rotate: #{rotate_y_distance}deg"
          ].join("; ")
        )
      end

      def chars = text.to_s.grapheme_clusters

      def char_style(index)
        "animation-delay: #{(index * duration / spread_value / [ chars.size, 1 ].max).round(3)}s"
      end

      private

      def spread_value = spread.to_f.positive? ? spread.to_f : 1.0

      # Seconds of rest between two passes, as in the original.
      def rest = chars.size * 0.05 / spread_value

      def cycle = duration.to_f + rest

      def ratio = duration.to_f / cycle
    end
  end
end

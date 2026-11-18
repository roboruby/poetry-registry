# frozen_string_literal: true

module Community
  module MagicuiAuroraText
    # Text filled with a slowly drifting multi-colour gradient. The words
    # are read by assistive technology from a visually hidden copy; the
    # painted copy is hidden from it.
    #
    # Adapted from magicui/aurora-text (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original keyframe and
    # colours are kept; colors: takes the theme's tokens or any others.
    #
    # @example A headline
    #   <%= magicui_aurora_text { "Ship faster" } %>
    class Component < Poetry::Core::Component
      helper :magicui_aurora_text

      AGENT_RULES = [
        "Inline decoration for a few words: colors: takes any CSS colors (the original's pink to sky by default; " \
        "pass var(--chart-1) and its like to follow the theme), speed: scales the drift (2 is twice as fast).",
        "The text is the block content; keep it short, the effect is the emphasis."
      ].freeze

      # The original's: pink, violet, blue, sky.
      DEFAULT_COLORS = %w[#FF0080 #7928CA #0070F3 #38bdf8].freeze

      option :colors, ActiveModel::Type::Value.new, default: DEFAULT_COLORS, doc: "CSS colors of the gradient, in order; the first repeats at the end."
      option :speed, :float, default: 1.0, doc: "Animation speed multiplier."

      part "magicui-aurora-text", "The inline-block root"
      part "magicui-aurora-text-fill", "The painted, animated gradient copy"

      def palette
        list = Array(colors).map(&:to_s).reject(&:empty?)
        list = DEFAULT_COLORS if list.empty?
        list
      end

      def fill_style
        gradient = (palette + [ palette.first ]).join(", ")
        duration = 10.0 / (speed.to_f.positive? ? speed.to_f : 1.0)
        "background-image: linear-gradient(135deg, #{gradient}); animation-duration: #{duration.round(3)}s;"
      end
    end
  end
end

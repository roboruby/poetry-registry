# frozen_string_literal: true

module Community
  module MagicuiShineBorder
    # An animated border: a radial gradient sweeps around the edge of its
    # container, masked down to a thin ring. Place it inside a relatively
    # positioned container; it fills it, follows its corner radius and
    # never takes pointer events. Decorative, so hidden from assistive
    # technology. The sweep stops under reduced motion.
    #
    # Adapted from Magic UI's shine-border (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A card with a two-color shine
    #   <div class="relative rounded-xl border p-6">
    #     <%= magicui_shine_border(shine_color: ["#A07CFE", "#FE8FB5"], border_width: 2) %>
    #     Content
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_shine_border

      AGENT_RULES = [
        "The parent must be position: relative with a border radius; the shine fills it and copies the radius.",
        "shine_color: takes one CSS color or a list; the default follows the theme's foreground."
      ].freeze

      option :border_width, :integer, default: 1, doc: "Width of the border in pixels."
      option :duration, :integer, default: 14, doc: "Seconds for one sweep."
      option :shine_color, ActiveModel::Type::Value.new, default: "var(--foreground)", doc: "A CSS color, or a list of colors."

      part "magicui-shine-border", "The masked gradient ring filling its container"

      def root_attributes
        super("aria-hidden" => "true", "style" => inline_style)
      end

      private

      def colors = Array(shine_color).join(",")

      def inline_style
        [
          "--border-width: #{border_width.to_i}px",
          "--duration: #{duration}s",
          "background-image: radial-gradient(transparent,transparent,#{colors},transparent,transparent)",
          "background-size: 300% 300%",
          "mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0)",
          "-webkit-mask: linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0)",
          "-webkit-mask-composite: xor",
          "mask-composite: exclude",
          "padding: var(--border-width)"
        ].join("; ")
      end
    end
  end
end

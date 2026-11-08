# frozen_string_literal: true

module Community
  module MagicuiGlareHover
    # A wrapper that sweeps a diagonal band of light across whatever it
    # holds when the pointer enters. Pure CSS: a pseudo-element carries the
    # gradient and slides its background position on hover. With play_once
    # the band jumps back instead of sweeping out when the pointer leaves.
    #
    # Adapted from Magic UI's glare-hover (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A card with a glare
    #   <%= magicui_glare_hover(background: "var(--card)", class: "rounded-xl p-6") { "Hover me" } %>
    class Component < Poetry::Core::Component
      helper :magicui_glare_hover

      AGENT_RULES = [
        "color: and background: take any CSS color; the defaults follow the theme. opacity: is 0 to 1.",
        "angle: is degrees, size: a percentage of the element, duration: milliseconds. width: and height: take any CSS length."
      ].freeze

      option :width, :string, doc: "A CSS width for the root, such as 100% or 320px."
      option :height, :string, doc: "A CSS height for the root, such as auto or 200px."
      option :background, :string, default: "var(--card)", doc: "The wrapper's background, any CSS color."
      option :color, :string, default: "var(--foreground)", doc: "The glare's color, any CSS color."
      option :opacity, :float, default: 0.5, doc: "The glare's strength, 0 to 1."
      option :angle, :integer, default: -45, doc: "The gradient's angle in degrees."
      option :size, :integer, default: 250, doc: "The glare tile's size, as a percentage of the element."
      option :duration, :integer, default: 650, doc: "How long the sweep takes, in milliseconds."
      option :play_once, :boolean, default: false, doc: "Sweep only on entering; leaving resets at once."

      part "magicui-glare-hover", "The root holding the content and the glare layer"

      def root_attributes
        vars = [
          "--gh-angle: #{angle}deg",
          "--gh-duration: #{duration}ms",
          "--gh-size: #{size}%",
          "--gh-rgba: color-mix(in srgb, #{color} #{(opacity.to_f * 100).round(2).to_s.sub(/\.0\z/, "")}%, transparent)",
          "background: #{background}"
        ]
        vars << "width: #{width}" if width.present?
        vars << "height: #{height}" if height.present?
        super("style" => vars.join("; "), "data-play-once" => (play_once ? "" : nil))
      end
    end
  end
end

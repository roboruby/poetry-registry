# frozen_string_literal: true

module Community
  module MagicuiShimmerButton
    # A dark pill button with a spark of light that slides back and forth
    # along its edge while it spins, a soft inner highlight that deepens on
    # hover and press, and a one-pixel press. Pure CSS: the spark is two
    # keyframes from this item's stylesheet, which hold still under reduced
    # motion.
    #
    # Adapted from Magic UI's shimmer-button (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A call to action
    #   <%= magicui_shimmer_button { "Get started" } %>
    class Component < Poetry::Core::Component
      helper :magicui_shimmer_button

      AGENT_RULES = [
        "The block is the label. Pass type: \"submit\" inside a form; the default is a plain button.",
        "background: and shimmer_color: take any CSS color and default to the theme's foreground and background, so the button inverts with the theme; shimmer_size: is the edge cut that frames the spark."
      ].freeze

      option :shimmer_color, :string, default: "var(--background)", doc: "The spark's color, any CSS color."
      option :shimmer_size, :string, default: "0.05em", doc: "How far the backdrop is inset from the edge; the spark shows in the gap."
      option :shimmer_duration, :string, default: "3s", doc: "One slide of the spark across the button."
      option :border_radius, :string, default: "100px", doc: "The corner radius, any CSS length."
      option :background, :string, default: "var(--foreground)", doc: "The button's fill, any CSS color."
      option :type, :string, default: "button", doc: "The button type."

      part "magicui-shimmer-button", "The button root"
      part "magicui-shimmer-button-spark", "The container that clips the traveling spark"

      def root_attributes
        super("type" => type,
              "style" => "--spread: 90deg; --shimmer-color: #{shimmer_color}; --radius: #{border_radius}; --speed: #{shimmer_duration}; --cut: #{shimmer_size}; --bg: #{background}")
      end
    end
  end
end

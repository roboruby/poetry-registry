# frozen_string_literal: true

module Community
  module CultUiEdgeBlur
    # A soft blur along the top or bottom edge: five stacked backdrop blurs
    # (1, 2, 3, 6 and 12 px) that share one gradient mask, so what scrolls
    # beneath it blurs more and more toward the edge. It takes no pointer
    # events and is hidden from assistive technology.
    #
    # The root is `fixed`, so it pins to the screen's edge. A transformed
    # ancestor (`transform-gpu`) holds it inside that ancestor instead, which
    # is how a framed preview keeps the blur inside its box.
    #
    # Adapted from cult-ui's edge-blur (MIT, Copyright (c) 2023 Jordan-Gilliam),
    # https://github.com/nolly-studio/cult-ui.
    #
    # @example A blur along the bottom of the screen
    #   <%= cult_ui_edge_blur %>
    #
    # @example A taller blur along the top
    #   <%= cult_ui_edge_blur(position: :top, height: 96) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_edge_blur

      POSITIONS = %w[top bottom].freeze
      BLURS = [ 1, 2, 3, 6, 12 ].freeze

      AGENT_RULES = [
        "The root is fixed to the screen's edge; put it in a transform-gpu (or otherwise transformed) box to keep it inside that box.",
        "Place it after the content it blurs, and give that content room under the edge."
      ].freeze

      option :position, :string, default: "bottom", doc: "Edge it sits on: bottom or top."
      option :height, :integer, default: 75, doc: "Height of the blurred band, in pixels."

      part "cult-ui-edge-blur", "The pointer-transparent overlay"
      part "cult-ui-edge-blur-layer", "One masked backdrop-blur layer"

      private

      def edge = POSITIONS.include?(position.to_s) ? position.to_s : "bottom"

      def root_style = "#{edge}: 0; height: #{height.to_i}px;"

      def mask = "linear-gradient(to #{edge == "top" ? "bottom" : "top"}, black, transparent)"

      def layer_style(blur)
        "backdrop-filter: blur(#{blur}px); -webkit-backdrop-filter: blur(#{blur}px); " \
          "mask-image: #{mask}; -webkit-mask-image: #{mask};"
      end
    end
  end
end

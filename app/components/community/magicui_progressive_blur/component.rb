# frozen_string_literal: true

module Community
  module MagicuiProgressiveBlur
    # An overlay of stacked backdrop blurs, each masked to a band of the
    # edge, so content scrolling beneath it blurs more and more toward the
    # edge. It takes no pointer events. Place it inside a relatively
    # positioned container.
    #
    # Adapted from Magic UI's progressive-blur (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A fade at the bottom of a scroller
    #   <%= magicui_progressive_blur(position: "bottom", height: "30%") %>
    class Component < Poetry::Core::Component
      helper :magicui_progressive_blur

      POSITIONS = %w[top bottom both].freeze
      DEFAULT_LEVELS = [ 0.5, 1, 2, 4, 8, 16, 32, 64 ].freeze
      CLEAR = "rgba(0,0,0,0)"
      SOLID = "rgba(0,0,0,1)"

      AGENT_RULES = [
        "Put it inside a relatively positioned container, after the content it blurs.",
        "blur_levels: needs at least three radii; the original's eight are the default."
      ].freeze

      option :position, :string, default: "bottom", doc: "Edge it sits on: top, bottom or both."
      option :height, :string, default: "30%", doc: "Height of the band (ignored for both, which fills the container)."
      option :blur_levels, ActiveModel::Type::Value.new, default: DEFAULT_LEVELS, doc: "Blur radii in pixels, from the lightest to the heaviest."

      part "magicui-progressive-blur", "The pointer-transparent overlay"
      part "magicui-progressive-blur-layer", "One masked backdrop-blur band"

      private

      def edge = POSITIONS.include?(position.to_s) ? position.to_s : "bottom"

      def levels = Array(blur_levels).presence || DEFAULT_LEVELS

      def root_height = edge == "both" ? "100%" : height

      def edge_style = { "top" => "top: 0;", "bottom" => "bottom: 0;", "both" => "top: 0; bottom: 0;" }.fetch(edge)

      def both_mask = "linear-gradient(#{CLEAR} 0%, #{SOLID} 5%, #{SOLID} 95%, #{CLEAR} 100%)"

      def direction = edge == "top" ? "to top" : "to bottom"

      def pct(value) = value.to_f.round(4).to_s.sub(/\.0\z/, "")

      # One [style, blur] pair per level: the first and last bands as the
      # original's pseudo layers, the middle ones as a sliding window.
      def layers
        last = levels.length - 1
        levels.each_with_index.map do |blur, i|
          mask =
            if edge == "both"
              both_mask
            elsif i.zero?
              "linear-gradient(#{direction}, #{CLEAR} 0%, #{SOLID} 12.5%, #{SOLID} 25%, #{CLEAR} 37.5%)"
            elsif i == last
              "linear-gradient(#{direction}, #{CLEAR} 87.5%, #{SOLID} 100%)"
            else
              s = i * 12.5
              m = (i + 1) * 12.5
              e = (i + 2) * 12.5
              "linear-gradient(#{direction}, #{CLEAR} #{pct(s)}%, #{SOLID} #{pct(m)}%, #{SOLID} #{pct(e)}%, #{CLEAR} #{pct(e + 12.5)}%)"
            end
          "z-index: #{i.zero? ? 1 : (i == last ? levels.length : i + 1)}; backdrop-filter: blur(#{pct(blur)}px); -webkit-backdrop-filter: blur(#{pct(blur)}px); mask-image: #{mask}; -webkit-mask-image: #{mask};"
        end
      end
    end
  end
end

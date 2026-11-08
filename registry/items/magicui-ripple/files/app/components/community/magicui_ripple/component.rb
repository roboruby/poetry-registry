# frozen_string_literal: true

module Community
  module MagicuiRipple
    # Concentric rings centred in a relative container, each pulsing in
    # turn, with a mask that fades them out toward the bottom.
    #
    # Adapted from magicui/ripple (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The rings are rendered on
    # the server; a CSS keyframe does the pulse.
    #
    # @example Behind a heading
    #   <%= magicui_ripple(size: 210, count: 8) %>
    class Component < Poetry::Core::Component
      helper :magicui_ripple

      AGENT_RULES = [
        "Decoration only: place it in a relative container; it is aria-hidden and ignores pointer events."
      ].freeze

      option :size, :integer, default: 210, doc: "Diameter in px of the innermost ring."
      option :opacity, :float, default: 0.24, doc: "Opacity of the innermost ring; each ring is 0.03 fainter."
      option :count, :integer, default: 8, doc: "Number of rings."
      option :duration, :string, default: "2s", doc: "Pulse length as a CSS time."

      part "magicui-ripple", "The masked layer filling its container"
      part "magicui-ripple-ring", "One ring"

      def rings
        Array.new(count) do |i|
          {
            style: "width: #{size + i * 70}px; height: #{size + i * 70}px; opacity: #{(opacity - i * 0.03).round(2)}; animation-delay: #{(i * 0.06).round(2)}s; --i: #{i};"
          }
        end
      end

      def root_attributes
        super("aria-hidden" => "true", "style" => "--duration: #{duration};")
      end
    end
  end
end

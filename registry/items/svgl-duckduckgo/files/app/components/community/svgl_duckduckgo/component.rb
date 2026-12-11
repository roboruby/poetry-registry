# frozen_string_literal: true

module Community
  module SvglDuckduckgo
    # The DuckDuckGo logo and wordmark as inline SVG, one drawing for light and
    # dark backgrounds. It is an image named by label:, or hidden from assistive
    # technology with decorative: true.
    #
    # Adapted from svgl's duckduckgo (MIT, Copyright (c) 2022 Pablo Hdez),
    # https://github.com/pheralb/svgl.
    #
    # @example Beside its name, at 24 px
    #   <%= svgl_duckduckgo(size: 24, decorative: true) %> DuckDuckGo
    # @example The wordmark
    #   <%= svgl_duckduckgo(wordmark: true) %>
    class Component < Poetry::Core::Component
      helper :svgl_duckduckgo

      AGENT_RULES = [
        "size: is the height in px; the width follows the logo's proportions.",
        "It is an image named by label:; pass decorative: true when the logo sits beside its own name."
      ].freeze

      option :size, :integer, default: 40, doc: "Height in px; the width follows the logo's proportions."
      option :wordmark, :boolean, default: false, doc: "Draw the wordmark instead of the logo."
      option :label, :string, default: "DuckDuckGo", doc: "The accessible name."
      option :decorative, :boolean, default: false,
                                    doc: "Hidden from assistive technology, for a logo beside its own name."

      part "svgl-duckduckgo", "The inline root: an image named by label:"
      part "svgl-duckduckgo-logo", "The logo, one drawing for light and dark backgrounds"
      part "svgl-duckduckgo-wordmark", "The wordmark, one drawing for light and dark backgrounds"

      private

      def root_attributes
        # An image named by label:, or hidden when decorative.
        super(decorative ? { "aria-hidden" => "true" } : { "role" => "img", "aria-label" => label })
      end

      # The width for the height asked for, in the viewBox's proportions.
      def width_for(width, height) = (size * width.to_f / height).round(2)
    end
  end
end

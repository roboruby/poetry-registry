# frozen_string_literal: true

module Community
  module MotionPrimitivesTextShimmer
    # A line of text in a muted color with a lighter band that sweeps across
    # it forever: a clipped two-layer gradient background whose position a
    # CSS keyframe moves. The band's width grows with the text length.
    #
    # Adapted from motion-primitives text-shimmer (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. The original
    # drives the background position with a motion library; a keyframe does
    # the same here, and the colors follow the theme.
    #
    # @example A loading line
    #   <%= motion_primitives_text_shimmer(text: "Generating code...") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_text_shimmer

      AGENT_RULES = [
        "Decoration for a short line of text such as a loading message; the text stays readable without the animation.",
        "tag: is the element that holds the text (p by default); spread: widens the highlight, duration: is seconds per sweep."
      ].freeze

      option :text, :string, required: true, doc: "The words to shimmer."
      option :tag, :string, default: "p", doc: "The element that holds the text."
      option :duration, :float, default: 2, doc: "Seconds for one sweep."
      option :spread, :float, default: 2, doc: "Highlight half-width in pixels per character."

      part "motion-primitives-text-shimmer", "The shimmering text"

      def root_attributes
        super("style" => "--spread: #{(text.to_s.length * spread).round(2)}px; --shimmer-duration: #{duration.round(2)}s")
      end
    end
  end
end

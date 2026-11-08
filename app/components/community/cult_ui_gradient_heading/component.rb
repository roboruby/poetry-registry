# frozen_string_literal: true

module Community
  module CultUiGradientHeading
    # A heading whose text is painted with a soft vertical gradient: the
    # gradient is the text span's background, clipped to the glyphs over
    # transparent text. Four tones, ten sizes that step up at the sm and lg
    # breakpoints, and six weights. The heading is an h3 unless tag: names
    # another element; class: and any other attributes land on it, and the
    # tone, size and weight on the text inside, as in the original.
    #
    # Adapted from cult-ui's gradient-heading (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version's asChild becomes tag:.
    #
    # @example A section title
    #   <%= cult_ui_gradient_heading(size: :xl) { "Release notes" } %>
    # @example A light heading over a dark band
    #   <%= cult_ui_gradient_heading(variant: :light, tag: :h2) { "Built in the open" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_gradient_heading

      requires_content "the heading text"

      # The tones: default and secondary are dark ink that turns light in
      # dark mode, pink paints the theme's primary colour, light stays light in both.
      VARIANTS = %i[default pink light secondary].freeze
      # The type steps, smallest to largest; default is md.
      SIZES = %i[default xxs xs sm md lg xl xll xxl xxxl].freeze
      # The font weights; default is bold, base the regular weight.
      WEIGHTS = %i[default thin base semi bold black].freeze
      # The elements the heading may render as.
      TAGS = %i[h1 h2 h3 h4 h5 h6 p div span].freeze

      AGENT_RULES = [
        "The text is the content block; pick tag: for the document outline (h3 by default), size: for the look.",
        "variant: :light is for dark surfaces and imagery; it stays light in both color schemes."
      ].freeze

      option :variant, :symbol, default: :default, doc: "The tone: :default, :pink (the theme's primary colour), :light or :secondary."
      option :size, :symbol, default: :default, doc: "The type step, :xxs to :xxxl; :default matches :md."
      option :weight, :symbol, default: :default, doc: "The weight: :thin, :base, :semi, :bold or :black; :default is bold."
      option :tag, :symbol, default: :h3, doc: "The element the heading renders as, h1 to h6, p, div or span."

      validates :variant, inclusion: { in: VARIANTS }
      validates :size, inclusion: { in: SIZES }
      validates :weight, inclusion: { in: WEIGHTS }
      validates :tag, inclusion: { in: TAGS }

      part "cult-ui-gradient-heading", "The heading element; class: and other attributes land here",
           states: { "data-variant" => { condition: "always - the resolved tone", values: VARIANTS.map(&:to_s) } }
      part "cult-ui-gradient-heading-text", "The text span carrying the gradient, the size and the weight"

      # Enforces the heading text.
      # @api private
      def before_render
        ensure_content!
      end

      # The heading element around the gradient text span.
      # @api private
      def call
        element_tag(tag, element_tag(:span, content, **text_attributes), **root_attributes)
      end

      # The root's attributes: the resolved tone over the core default.
      def root_attributes
        super("data-variant" => variant)
      end

      private

      # The text span's slot and classes: the gradient base, then the
      # tone, size and weight, merged the way the original's cn() does.
      def text_attributes
        steps = [ css(:"variant_#{variant}"), css(:"size_#{size}"), css(:"weight_#{weight}") ].join(" ")
        element_attributes(:text, { "class" => css(:text, class: steps) })
      end
    end
  end
end

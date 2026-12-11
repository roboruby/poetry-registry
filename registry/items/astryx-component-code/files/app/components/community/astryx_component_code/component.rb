# frozen_string_literal: true

module Community
  module AstryxComponentCode
    # Inline code: a <code> in the theme's mono font at 14px with the
    # surrounding line height, on the muted fill, 4px of padding inline and
    # the inner corner. color: is primary (the foreground, the default),
    # secondary (the muted foreground) or inherit; size: :inherit takes the
    # surrounding text's size and line height, for code inside larger or
    # smaller text. The element reads left to right inside right-to-left
    # text, and a caller's dir: still wins. For several lines, use Poetry's
    # code block.
    #
    # Adapted from Astryx's Code (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Code/Code.tsx
    # at v0.7.22.
    #
    # @example In a sentence
    #   <p>Run <%= astryx_component_code { "npm install" } %> to add the package.</p>
    # @example Inside smaller text
    #   <small>Set <%= astryx_component_code(size: :inherit) { "variant" } %> first.</small>
    class Component < Poetry::Core::Component
      helper :astryx_component_code

      AGENT_RULES = [
        "The content is the code, as text; it renders a <code> and stays inline.",
        "Inside text of another size, pass size: :inherit so the code takes that size and line height.",
        "For a block of code on several lines, use Poetry's code block."
      ].freeze

      COLORS = %i[primary secondary inherit].freeze
      SIZES = %i[inherit].freeze

      option :color, :symbol, default: :primary, doc: "The text colour: primary (the foreground), secondary (the muted foreground) or inherit."
      option :size, :symbol, doc: "Pass inherit to take the surrounding font size and line height; unset is the type scale's 14px."

      validates :color, inclusion: { in: COLORS }
      validates :size, inclusion: { in: SIZES }, allow_nil: true

      part "astryx-component-code", "The code element",
           states: {
             "data-color" => { condition: "always - the colour role", values: COLORS.map(&:to_s) },
             "data-size" => { condition: "set when size: is", values: SIZES.map(&:to_s) }
           }

      # Enforces the code.
      # @api private
      def before_render
        ensure_content!
      end

      # The code element.
      # @api private
      def call
        element_tag(:code, content, **root_attributes)
      end

      # The root's attributes: left to right, the colour and the size as
      # data attributes the stylesheet reads.
      def root_attributes
        attrs = { "dir" => "ltr", "data-color" => color.to_s }
        attrs["data-size"] = size.to_s if size
        super(attrs)
      end
    end
  end
end

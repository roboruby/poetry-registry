# frozen_string_literal: true

module Community
  module MagicuiKineticText
    # Text split into letters that swell in font weight and gain an outline
    # on hover, with the neighbouring letters easing up in weight beside
    # the hovered one. Pure CSS: the letters are server-rendered spans
    # styled with sibling selectors, so no JavaScript runs. The letters are
    # hidden from assistive technology and the whole text is given once in
    # a screen-reader-only span.
    #
    # Adapted from Magic UI's kinetic-text (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A headline
    #   <%= magicui_kinetic_text(text: "Kinetic", class: "text-6xl") %>
    class Component < Poetry::Core::Component
      helper :magicui_kinetic_text

      # The elements the text may render as.
      TAGS = %i[h1 h2 h3 h4 h5 h6 p span].freeze

      AGENT_RULES = [
        "text: is a plain string; it is split into one span per character, so keep it short (a headline, not a paragraph).",
        "Size and colour come from class: on the root (text-6xl, text-foreground); the effect scales with the font size."
      ].freeze

      option :text, :string, doc: "The text to render, one span per character."
      option :tag, :symbol, default: :h1, doc: "The element: h1 to h6, p or span."

      validates :text, presence: true
      validates :tag, inclusion: { in: TAGS }

      part "magicui-kinetic-text", "The text element; class: and other attributes land here"
      part "magicui-kinetic-text-letter", "One letter span"

      # The root with the effect's two length variables.
      # @api private
      def call
        element_tag(tag, safe_join(letters), **root_attributes("style" => "--hover-padding: calc(1em / 12); --text-stroke-width: calc(1em * 125 / 6000)"))
      end

      private

      def letters
        text.each_char.map do |letter|
          element_tag(:span, letter == " " ? " " : letter, **element_attributes(:letter, { "class" => css(:letter), "aria-hidden" => "true" }))
        end << element_tag(:span, text, class: "sr-only")
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiLineShadowText
    # Text with a striped shadow offset behind it: a pseudo-element repeats
    # the text, fills it with a thin diagonal-line pattern clipped to the
    # letters, and slides the pattern slowly so the lines drift.
    #
    # Adapted from Magic UI's line-shadow-text (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original wraps a motion
    # element; a CSS keyframe does the drift here.
    #
    # @example A headline
    #   <%= magicui_line_shadow_text(text: "Poetry", class: "text-6xl font-bold") %>
    class Component < Poetry::Core::Component
      helper :magicui_line_shadow_text

      AGENT_RULES = [
        "Plain text only: the shadow repeats the text, so markup inside is not supported. Size it with classes.",
        "shadow_color: is any CSS colour or var(--token); the default is the theme foreground."
      ].freeze

      TAGS = %w[span div h1 h2 h3 h4 h5 h6 p li article section].freeze

      option :text, :string, doc: "The text; the block is used when this is absent."
      option :shadow_color, :string, default: "var(--foreground)", doc: "Any CSS colour for the shadow lines."
      option :tag, :string, default: "span", doc: "The element: span, div, h1 to h6, p, li, article or section."

      part "magicui-line-shadow-text", "The text element carrying the shadow"

      def root_attributes
        super("data-text" => content_text, "style" => "--shadow-color: #{shadow_color}")
      end

      def content_text
        @content_text ||= (text.presence || content.to_s.strip).to_s
      end

      def root_tag = TAGS.include?(tag.to_s) ? tag.to_sym : :span
    end
  end
end

# frozen_string_literal: true

module Community
  module AstryxComponentBlockquote
    # A quotation: one blockquote with a rule on its inline-start edge,
    # padding after it and secondary text colour. cite: adds the source in a
    # bare cite element after the quoted content, never inside a footer (a
    # footer in a blockquote is read as a page-level contentinfo landmark).
    # The rule and padding are logical properties, so they move to the right
    # edge in right-to-left text.
    #
    # Adapted from Astryx's Blockquote (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Blockquote/Blockquote.tsx at v0.7.22.
    #
    # @example A quotation with its source
    #   <%= astryx_component_blockquote(cite: "Steve Jobs") { "Stay hungry." } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_blockquote

      requires_content "the quoted text"

      AGENT_RULES = [
        "Use it for quoted text, testimonials and excerpts from a source; a callout or note is a banner or alert instead.",
        "Pass the source as cite:, a string, not as your own footer inside the content.",
        "The look is in the base layer: a class: on it (a margin, a width) wins."
      ].freeze

      option :cite, :string, doc: "The source of the quotation, shown after it in a cite element. Blank shows none."

      part "astryx-component-blockquote", "The blockquote element: the rule, the padding and the secondary text colour"

      # Enforces the content.
      # @api private
      def before_render
        ensure_content!
      end

      # The blockquote, holding the content and the cite.
      # @api private
      def call
        element_tag(:blockquote, safe_join([ content, cite_tag ]), **root_attributes)
      end

      private

      def cite_tag
        return if cite.blank?

        content_tag(:cite, cite, class: Style::CITE)
      end
    end
  end
end

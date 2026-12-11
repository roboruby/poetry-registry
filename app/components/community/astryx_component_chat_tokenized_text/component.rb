# frozen_string_literal: true

module Community
  module AstryxComponentChatTokenizedText
    # Text with serialized token values (@mentions, #tags, /commands)
    # replaced by inline badges. Each token's value is matched literally in
    # the text, in one pass over all values in the order given, and swapped
    # for a box one line tall holding a badge (a label, a variant, an
    # optional icon) or, for a custom token, the block's content. Text that
    # matches nothing, or no tokens, renders as it is. The text is always
    # escaped; only a custom token's own markup is trusted.
    #
    # Adapted from Astryx's ChatTokenizedText (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Chat/ChatTokenizedText.tsx at v0.7.22, with the
    # ChatComposerToken type of ChatComposerInput.tsx.
    #
    # @example A mention and a tag inside a bubble
    #   <%= astryx_component_chat_tokenized_text(
    #         text: "@cindy filed #bug for the sprint",
    #         tokens: [ { value: "@cindy", label: "@Cindy", variant: :blue },
    #                   { value: "#bug", label: "#bug", variant: :error } ]
    #       ) %>
    # @example A custom token, drawn by the block
    #   <%= astryx_component_chat_tokenized_text(text: "ping /deploy now", tokens: [ { value: "/deploy", custom: true } ]) do |token| %>
    #     <code><%= token[:value] %></code>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_chat_tokenized_text

      AGENT_RULES = [
        "tokens: is a list of hashes: { value:, label:, variant:, icon: } for a badge, { value:, custom: true } (or render: a proc) for one the block draws.",
        "Reuse the composer's token definitions here so serialized values and visible labels agree; keep values non-empty and stable.",
        "The words around a token stay in the message: never rely on a token's label alone for meaning."
      ].freeze

      # The original's neutral and status variants, as Poetry's badge
      # variants; every other name is a palette hue class of the badge restyle.
      STATUS = { "neutral" => :secondary, "info" => :info, "success" => :success,
                 "warning" => :warning, "error" => :destructive }.freeze
      HUES = %w[blue cyan green orange pink purple red teal yellow].freeze

      option :text, :string, doc: "The message text holding the serialized token values; escaped, never trusted as markup."
      option :tokens, ActiveModel::Type::Value.new, default: [],
                                                    doc: "Token definitions: { value:, label:, variant:, icon: } for a badge, { value:, custom: true } or { value:, render: proc } for caller content."

      part "astryx-component-chat-tokenized-text", "The inline root"
      part "astryx-component-chat-tokenized-text-token", "The inline box, one line tall, around each token"

      # Keeps the block, which draws a custom token and takes the token.
      # @api private
      def render_in(view_context, &block)
        @token_block = block
        super
      end

      # The root and its parts.
      # @api private
      def call
        element_tag(:span, safe_join(parts), **root_attributes)
      end

      private

      def definitions
        @definitions ||= Array(tokens).filter_map do |token|
          token = token.to_h.with_indifferent_access
          token if token[:value].to_s.present?
        end
      end

      def parts
        source = text.to_s
        return [ source ] if definitions.empty? || source.empty?

        lookup = definitions.to_h { [ _1[:value].to_s, _1 ] }
        pattern = Regexp.new(definitions.map { Regexp.escape(_1[:value].to_s) }.join("|"))
        pieces = []
        rest = source
        while (found = pattern.match(rest))
          pieces << found.pre_match unless found.pre_match.empty?
          pieces << token_box(lookup.fetch(found[0]))
          rest = found.post_match
        end
        pieces << rest unless rest.empty?
        pieces
      end

      def token_box(token)
        element_tag(:span, token_content(token), **element_attributes(:token))
      end

      def token_content(token)
        if token[:render].respond_to?(:call)
          token[:render].call.to_s
        elsif token[:custom] && @token_block
          helpers.capture(token, &@token_block)
        else
          badge(token)
        end
      end

      def badge(token)
        variant = token[:variant].to_s
        options = { variant: STATUS.fetch(variant, :secondary) }
        options[:class] = "astryx-component-badge-#{variant}" if HUES.include?(variant)
        render(Poetry::Ui::Badge::Component.new(**options)) do
          glyph = render(Poetry::Ui::Icon::Component.new(name: token[:icon].to_sym)) if token[:icon].present?
          safe_join([ glyph, element_tag(:span, token[:label].to_s, class: "astryx-component-badge-label") ])
        end
      end
    end
  end
end

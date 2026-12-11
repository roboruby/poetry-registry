# frozen_string_literal: true

module Community
  module AstryxComponentRichtextRichTextView
    # A stored rich text document, drawn read-only: the serialized Lexical
    # editor state the rich text editor writes, shown in the editor's look
    # without its field, label or surface. It is document content, not a
    # form control: no role, no tab stop, nothing editable, and no script.
    #
    # The server draws the document with the editor's Document and wraps it
    # in an element wearing the class that scopes the document's type,
    # spacing and 680px measure, so it reads exactly like the text inside
    # the editor. A value that does not parse (stale or foreign content)
    # draws nothing, or the block given, or error_fallback:, never an error;
    # the parse failure is logged.
    #
    # Left out of the original: its nodes, markdown_extensions,
    # code_languages, plugins, namespace and on_parse_error options, which
    # belong to Lexical's client runtime.
    #
    # Adapted from Astryx's RichTextView (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/richtext/src/RichTextView.tsx at v0.7.22.
    #
    # @example A saved post body
    #   <%= astryx_component_richtext_rich_text_view(value: @post.body_json) %>
    #
    # @example Text for a value that cannot be read
    #   <%= astryx_component_richtext_rich_text_view(value: @post.body_json, error_fallback: "This content could not be shown.") %>
    class Component < Poetry::Core::Component
      helper :astryx_component_richtext_rich_text_view

      Document = Community::AstryxComponentRichtextRichTextEditor::Document

      AGENT_RULES = [
        "value: is the editor's serialized state (a JSON String or a Hash), the same value astryx_component_richtext_rich_text_editor posts.",
        "It is content, not a field: give it a heading or label of your own where one is needed.",
        "An unreadable value draws nothing unless error_fallback: or a block is given."
      ].freeze

      option :value, ActiveModel::Type::Value.new, doc: "The document: Lexical's serialized editor state, as a JSON String or a Hash."
      option :error_fallback, :string, doc: "Text shown instead when value does not parse. A block takes its place; with neither, nothing shows."

      part "astryx-component-richtext-rich-text-view", "The document's root: a block wearing the editor's document class, with no role."

      # The document, or what stands in for an unreadable one.
      # @api private
      def call
        element_tag(:div, body, **root_attributes)
      end

      private

      def document = @document ||= Document.new(value)

      def readable? = value.present? && document.valid?

      def body
        return document.to_html if readable?

        Rails.logger.warn("#{self.class.name}: the value could not be read as a rich text document")
        content.presence || error_fallback.to_s
      end
    end
  end
end

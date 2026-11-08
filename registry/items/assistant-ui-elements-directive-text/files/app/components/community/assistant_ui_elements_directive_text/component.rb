# frozen_string_literal: true

module Community
  module AssistantUiElementsDirectiveText
    # Text that may carry directives, drawn as inline chips. A directive is
    # `:type[label]` with an optional `{name=id}` (the id defaults to the
    # label), the syntax the composer trigger popover writes. The text is
    # parsed on the server into text and mention segments; text with no
    # directive renders as plain text, and anything malformed (`:x[unclosed`)
    # stays text. Each mention is a secondary badge with data-directive-type,
    # data-directive-id and an aria-label of "<type>: <label>", and an icon
    # picked by its type (icons:) or fallback_icon:. The root is an inline
    # span, so it sits inside a paragraph.
    #
    # Adapted from assistant-ui's elements-directive-text (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A message with two mentions
    #   <p><%= assistant_ui_elements_directive_text(text: "Read :file[README.md] with :tool[grep]", icons: { "file" => "file-text" }, fallback_icon: "wrench") %></p>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_directive_text

      DIRECTIVE = /:([\w-]+)\[([^\]\n]*)\](?:\{name=([^}\n]*)\})?/

      AGENT_RULES = [
        "text: uses :type[label] with an optional {name=id}; icons: maps a type string to a lucide icon name and " \
        "fallback_icon: is the lucide name for any other type. The component is an inline span: place it inside a paragraph."
      ].freeze

      option :text, :string, default: "", doc: "The text, with :type[label]{name=id} directives."
      option :icons, ActiveModel::Type::Value.new, default: {}, doc: "Maps a directive type to a lucide icon name."
      option :fallback_icon, :string, doc: "The lucide icon name for a type icons: does not list."

      part "assistant-ui-elements-directive-text", "The inline root"
      part "assistant-ui-elements-directive-text-chip", "A mention chip, a Poetry badge with data-directive-type and data-directive-id"

      # Text and mention segments, in order. Plain text yields no segments.
      def segments
        @segments ||= begin
          source = text.to_s
          list = []
          pos = 0
          source.scan(DIRECTIVE) do
            match = Regexp.last_match
            list << { kind: :text, text: source[pos...match.begin(0)] } if match.begin(0) > pos
            label = match[2]
            id = match[3].presence || label
            list << { kind: :mention, type: match[1], label: label, id: id }
            pos = match.end(0)
          end
          list << { kind: :text, text: source[pos..] } if pos < source.length
          list
        end
      end

      # No whitespace between segments: the markup is built in one piece.
      def call
        element_tag(:span, **root_attributes) do
          next text.to_s if plain?

          safe_join(segments.map { |segment| segment[:kind] == :text ? text_span(segment[:text]) : chip(segment) })
        end
      end

      def plain? = segments.none? { |segment| segment[:kind] == :mention }

      def icon_for(type)
        map = icons.to_h.with_indifferent_access
        (map[type].presence || fallback_icon.presence)&.to_sym
      end

      private

      def text_span(value) = element_tag(:span, value, **element_attributes(:text))

      def chip(segment)
        icon = icon_for(segment[:type])
        options = { variant: :secondary, class: css(:chip),
                    data: { "directive-type" => segment[:type], "directive-id" => segment[:id] },
                    aria: { label: "#{segment[:type]}: #{segment[:label]}" } }
        render(Poetry::Ui::Badge::Component.new(**options)) do
          safe_join([ icon ? render(Poetry::Ui::Icon::Component.new(name: icon)) : nil, segment[:label] ].compact)
        end
      end
    end
  end
end

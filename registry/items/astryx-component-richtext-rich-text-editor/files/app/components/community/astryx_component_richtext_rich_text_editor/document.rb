# frozen_string_literal: true

require "json"

module Community
  module AstryxComponentRichtextRichTextEditor
    # A rich text document as the editor stores it, the serialized Lexical
    # editor state JSON, read and drawn on the server: the HTML the editor
    # shows before Lexical mounts (and whenever it cannot), in the classes
    # the editor gives Lexical as its theme, so the two look the same.
    #
    #   doc = Community::AstryxComponentRichtextRichTextEditor::Document.new(json)
    #   doc.to_html  # => the blocks, html_safe; wrap them in an element with
    #                #    the class Document::SCOPE for the document's type
    #   doc.text     # => the plain text, as Lexical counts it
    #   doc.empty?   # => true for nothing but one empty paragraph
    #   doc.valid?   # => false when the value does not parse
    #
    # It draws paragraphs, headings h1-h6, quotes, bullet, number and check
    # lists (and the original's task items in bullet lists) at any depth,
    # a task item as a list item holding a real checkbox (no tab stop,
    # read-only, or disabled with the document) named by the item's text,
    # the text formats of the bitmask (bold, italic, underline,
    # strikethrough, code, subscript, superscript, highlight), links (only
    # http, https, mailto, tel and relative targets keep their address),
    # line breaks, tabs, code blocks with their language, horizontal rules
    # and tables. A node it does not know renders its children.
    #
    # Adapted from Astryx's RichText theme (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/richtext/src/editorTheme.ts and editorNodes.ts at v0.7.22,
    # with the markup Lexical's nodes draw.
    class Document
      include ActionView::Helpers::TagHelper
      include ActionView::Helpers::OutputSafetyHelper

      PREFIX = "astryx-component-richtext-rich-text-editor-"
      # The class the document's type, spacing and measure are scoped to.
      SCOPE = "#{PREFIX}document".freeze

      # Lexical's editor theme: a class for each node the editor draws.
      THEME = {
        paragraph: "#{PREFIX}p",
        heading: (1..6).to_h { [ :"h#{_1}", "#{PREFIX}h#{_1}" ] },
        quote: "#{PREFIX}quote",
        list: {
          ul: "#{PREFIX}ul", ol: "#{PREFIX}ol", checklist: "#{PREFIX}checklist",
          listitem: "#{PREFIX}li", nested: { listitem: "#{PREFIX}li-nested" },
          listitemChecked: "#{PREFIX}li-checked", listitemUnchecked: "#{PREFIX}li-unchecked",
          ulDepth: %w[disc circle square].map { "#{PREFIX}#{_1}" },
          olDepth: %w[decimal alpha roman].map { "#{PREFIX}#{_1}" }
        },
        link: "#{PREFIX}link",
        text: {
          bold: "#{PREFIX}bold", italic: "#{PREFIX}italic", underline: "#{PREFIX}underline",
          strikethrough: "#{PREFIX}strike", underlineStrikethrough: "#{PREFIX}underline-strike",
          code: "#{PREFIX}code", subscript: "#{PREFIX}sub", superscript: "#{PREFIX}sup", highlight: "#{PREFIX}highlight"
        },
        code: "#{PREFIX}code-block",
        hr: "#{PREFIX}hr", hrSelected: "#{PREFIX}hr-selected",
        table: "#{PREFIX}table", tableRow: "#{PREFIX}table-row", tableCell: "#{PREFIX}table-cell",
        tableCellHeader: "#{PREFIX}table-cell-header", tableCellSelected: "#{PREFIX}table-cell-selected",
        tableScrollableWrapper: "#{PREFIX}table-wrapper"
      }.freeze

      # Lexical's text format bits, in the order its classes are written.
      FORMATS = { bold: 1, italic: 2, strikethrough: 4, underline: 8, code: 16, subscript: 32, superscript: 64,
                  highlight: 128 }.freeze
      SAFE_SCHEMES = %w[http https mailto tel].freeze
      HEADINGS = %w[h1 h2 h3 h4 h5 h6].freeze
      ALIGNMENTS = %w[left center right justify start end].freeze
      MAX_INDENT = 6
      # The class of a task item's checkbox wrapper, and the original's check.
      TASK_BOX = "#{PREFIX}task-box".freeze
      CHECK_PATH = "M8.5 2.5L4 7.5L1.5 5"

      # value: the JSON string Lexical's editorState.toJSON() serializes, or
      # that hash; nil or "" is the empty document.
      # disabled: links are inert (no tab stop, announced disabled) and task
      # checkboxes are disabled; otherwise they are read-only.
      def initialize(value, disabled: false)
        @value = value
        @disabled = disabled
      end

      # The root node's hash, or nil when the value is blank or does not
      # parse as a Lexical document.
      def root
        return @root if defined?(@root)

        @root = begin
          data = @value.is_a?(String) ? (JSON.parse(@value) if @value.strip.present?) : @value
          data = data.to_h.deep_stringify_keys if data.respond_to?(:to_h)
          data.is_a?(Hash) && data["root"].is_a?(Hash) ? data["root"] : nil
        rescue JSON::ParserError
          nil
        end
      end

      # Whether the value parsed (a blank value is the empty document).
      def valid? = root.present? || @value.blank?

      # Nothing but one empty, unindented paragraph: the placeholder shows.
      def empty?
        blocks = children(root)
        return true if blocks.empty?
        return false if blocks.size > 1

        block = blocks.first
        block["type"] == "paragraph" && block["indent"].to_i.zero? && text.empty?
      end

      # The plain text, as Lexical's getTextContent() writes it: two line
      # breaks after each block but the last, one per line break.
      def text = @text ||= text_of(root || {})

      # The blocks, html_safe. An empty document is one empty paragraph.
      def to_html
        blocks = children(root)
        return paragraph({ "type" => "paragraph" }) if blocks.empty?

        safe_join(blocks.map { draw(_1, 0) })
      end

      private

      def children(node) = Array(node&.fetch("children", nil)).grep(Hash)

      def text_of(node)
        case node["type"]
        when "text", "code-highlight" then node["text"].to_s
        when "tab" then "\t"
        when "linebreak" then "\n"
        when "horizontalrule" then "\n"
        else
          kids = children(node)
          kids.each_with_index.map do |child, index|
            text = text_of(child)
            element?(child) && !inline?(child) && index < kids.size - 1 ? "#{text}\n\n" : text
          end.join
        end
      end

      def element?(node) = node.key?("children")
      def inline?(node) = %w[link autolink].include?(node["type"])

      # One node, by its type. A list carries its depth to its nested lists.
      def draw(node, depth)
        case node["type"]
        when "paragraph" then paragraph(node)
        when "heading" then block(HEADINGS.include?(node["tag"]) ? node["tag"] : "h1", node, THEME[:heading][node["tag"].to_s.to_sym])
        when "quote" then block(:blockquote, node, THEME[:quote])
        when "list" then list(node, depth)
        when "code" then code_block(node)
        when "horizontalrule" then tag.hr(class: THEME[:hr])
        when "table" then table(node)
        when "link", "autolink" then link(node)
        when "text", "code-highlight" then text_node(node)
        when "tab" then text_node(node.merge("text" => "\t"))
        when "linebreak" then tag.br
        else inline(node)
        end
      end

      def inline(node)
        return text_node(node) if node.key?("text")

        safe_join(children(node).map { draw(_1, 0) })
      end

      def paragraph(node) = block(:p, node, THEME[:paragraph])

      # A block element: its class, its indent and alignment as data the
      # stylesheet reads, a line break holding an empty block's height.
      def block(name, node, klass)
        kids = children(node)
        body = kids.empty? ? tag.br : safe_join(kids.map { draw(_1, 0) })
        content_tag(name, body, class: klass, **block_data(node))
      end

      def block_data(node)
        indent = node["indent"].to_i.clamp(0, MAX_INDENT)
        align = node["format"].to_s
        data = {}
        data["data-#{PREFIX}indent"] = indent if indent.positive?
        data["data-#{PREFIX}align"] = align if ALIGNMENTS.include?(align)
        data
      end

      # A list: its tag's class, the marker of its depth, and its items,
      # numbered as Lexical numbers them (a nested list's wrapper item takes
      # no number of its own).
      def list(node, depth)
        type = node["listType"].to_s
        type = node["tag"] == "ol" ? "number" : "bullet" unless %w[bullet number check].include?(type)
        name = type == "number" ? :ol : :ul
        markers = THEME[:list][:"#{name}Depth"]
        classes = [ THEME[:list][name], (THEME[:list][:checklist] if type == "check"), markers[depth % markers.size] ]
        start = [ node["start"].to_i, 1 ].max
        number = start
        items = children(node).map do |item|
          wrapper = nested?(item)
          value = number
          number += 1 unless wrapper
          list_item(item, type, depth, value)
        end
        content_tag(name, safe_join(items), class: classes.compact.join(" "), start: (start if name == :ol && start != 1))
      end

      def nested?(item) = children(item).any? { _1["type"] == "list" }

      # A list item. A task stays a list item, marked for the stylesheet,
      # and holds its checkbox at its start.
      def list_item(item, type, depth, value)
        nested = nested?(item)
        classes = [ THEME[:list][:listitem], (THEME[:list][:nested][:listitem] if nested) ]
        attrs = { value: (value if type == "number") }
        state = task_state(item, type) unless nested
        if state
          classes << THEME[:list][state == :checked ? :listitemChecked : :listitemUnchecked] if type == "check"
          attrs["data-#{PREFIX}task"] = ""
        end
        kids = children(item)
        body = kids.map { _1["type"] == "list" ? list(_1, depth + 1) : draw(_1, depth) }
        body = kids.empty? ? [ tag.br ] : body
        body.unshift(task_box(item, state)) if state
        content_tag(:li, safe_join(body), class: classes.compact.join(" "), **attrs)
      end

      # A check list's item is a task; so is a bulleted item the original
      # marked a task in its node state.
      def task_state(item, type)
        state = item["$"].is_a?(Hash) ? item["$"] : {}
        if type == "check" then item["checked"] == true ? :checked : :unchecked
        elsif type == "bullet" && state["astryxTask"] == true then state["astryxTaskChecked"] == true ? :checked : :unchecked
        end
      end

      # A task's checkbox: no tab stop, named by the item's text, read-only
      # (disabled with the document), the check drawn over it.
      def task_box(item, state)
        label = text_of(item).strip.presence ||
                I18n.t("community.astryx_component_richtext_rich_text_editor.task", default: "Task")
        input = tag.input(type: "checkbox", tabindex: "-1", "aria-label": label, checked: state == :checked,
                          disabled: @disabled, "aria-readonly": ("true" unless @disabled))
        check = content_tag(:svg, tag.path(d: CHECK_PATH, fill: "none", stroke: "currentColor", "stroke-width": "1.5",
                                           "stroke-linecap": "round", "stroke-linejoin": "round"),
                            viewBox: "0 0 10 10", "aria-hidden": "true", focusable: "false")
        content_tag(:span, safe_join([ input, check ]), class: TASK_BOX)
      end

      def code_block(node)
        language = node["language"].to_s.presence
        body = safe_join(children(node).map { _1["type"] == "linebreak" ? tag.br : text_node(_1, in_code: true) })
        content_tag(:code, body, class: THEME[:code], spellcheck: "false", "data-language": language)
      end

      def table(node)
        rows = children(node).map do |row|
          cells = children(row).map do |cell|
            header = cell["headerState"].to_i.positive?
            classes = [ THEME[:tableCell], (THEME[:tableCellHeader] if header) ].compact.join(" ")
            span = { colspan: (cell["colSpan"] if cell["colSpan"].to_i > 1), rowspan: (cell["rowSpan"] if cell["rowSpan"].to_i > 1) }
            content_tag(header ? :th : :td, safe_join(children(cell).map { draw(_1, 0) }), class: classes, **span)
          end
          content_tag(:tr, safe_join(cells), class: THEME[:tableRow])
        end
        tag.div(content_tag(:table, tag.tbody(safe_join(rows)), class: THEME[:table]), class: THEME[:tableScrollableWrapper])
      end

      # A link keeps its address only when the scheme is allowed; disabled,
      # it is no tab stop and is announced disabled.
      def link(node)
        href = safe_href(node["url"])
        attrs = { class: THEME[:link], href:, title: node["title"].presence }
        if href
          attrs[:target] = node["target"].presence
          attrs[:rel] = node["rel"].presence
        end
        attrs.merge!(tabindex: "-1", "aria-disabled": "true") if @disabled && href
        content_tag(:a, safe_join(children(node).map { draw(_1, 0) }), **attrs)
      end

      def safe_href(url)
        url = url.to_s.strip
        return if url.empty?
        return url if url.start_with?("/", "#", "?") && !url.start_with?("//")

        scheme = url[/\A([a-z][a-z0-9+.-]*):/i, 1]
        url if scheme && SAFE_SCHEMES.include?(scheme.downcase)
      end

      # Text in Lexical's tags: code, highlight, subscript and superscript
      # outside, strong, em or span inside, the format classes on the inner
      # one.
      def text_node(node, in_code: false)
        format = node["format"].to_i
        on = FORMATS.select { |_, bit| format.anybits?(bit) }.keys
        outer = if on.include?(:code) && !in_code then :code
        elsif on.include?(:highlight) then :mark
        elsif on.include?(:subscript) then :sub
        elsif on.include?(:superscript) then :sup
        end
        inner = if on.include?(:bold) then :strong
        elsif on.include?(:italic) then :em
        else :span
        end
        span = content_tag(inner, node["text"].to_s, class: format_classes(on).presence)
        outer ? content_tag(outer, span, spellcheck: ("false" if outer == :code)) : span
      end

      def format_classes(on)
        text = THEME[:text]
        names = on.map { text[_1] }
        if on.include?(:underline) && on.include?(:strikethrough)
          names -= [ text[:underline], text[:strikethrough] ]
          names << text[:underlineStrikethrough]
        end
        names.join(" ")
      end
    end
  end
end

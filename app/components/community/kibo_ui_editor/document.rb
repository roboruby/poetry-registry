# frozen_string_literal: true

require "json"

module Community
  module KiboUiEditor
    # A document as the editor stores it, drawn on the server: the HTML the
    # editor shows before its engine loads (and whenever it cannot), with
    # the classes the editor gives each node, so the two look the same.
    #
    #   doc = Community::KiboUiEditor::Document.new(json_or_html)
    #   doc.to_html     # => the blocks, html_safe
    #   doc.words       # => the word count, as the editor counts it
    #   doc.characters  # => the character count, as the editor counts it
    #   doc.empty?      # => true when the placeholder shows
    #
    # content: is the editor's JSON (a Hash, or a String holding it), or
    # HTML. JSON draws paragraphs, headings 1 to 6, bullet, numbered and
    # to-do lists at any depth, quotes, code blocks (highlighted by rouge
    # when the host bundles it), horizontal rules, line breaks, tables and
    # the bold, italic, underline, strike, code, link, subscript and
    # superscript marks; a node it does not know draws its children. HTML
    # is sanitized and given the same classes.
    #
    # Adapted from Kibo UI's editor (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo: the classes its
    # EditorProvider gives the editor's nodes.
    class Document
      include ActionView::Helpers::TagHelper
      include ActionView::Helpers::OutputSafetyHelper
      include ActionView::Helpers::SanitizeHelper

      # The classes each node takes, in the editor and here.
      CLASSES = {
        bullet_list: "list-outside list-disc pl-4",
        ordered_list: "list-outside list-decimal pl-4",
        list_item: "leading-normal",
        blockquote: "border-l-2 pl-2",
        code: "rounded-md bg-muted px-1.5 py-1 font-medium font-mono",
        horizontal_rule: "mt-4 mb-6 border-muted-foreground border-t",
        code_block: "kibo-ui-editor-code-block cn-code-block-code rounded-md border p-4 text-sm bg-background text-foreground",
        table: "relative m-0 mx-auto my-3 w-full table-fixed border-collapse overflow-hidden rounded-none text-sm",
        table_row: "relative box-border min-w-[1em] border p-1 text-start align-top",
        table_cell: "relative box-border min-w-[1em] border p-1 text-start align-top",
        table_header: "relative box-border min-w-[1em] border bg-secondary p-1 text-start align-top font-semibold " \
                      "text-muted-foreground",
        task_list: "before:translate-x-[17px]",
        task_item: "flex items-start gap-1"
      }.freeze

      # The class the editor's placeholder rides on an empty document.
      EMPTY = "is-editor-empty"
      HEADINGS = (1..6).freeze
      SAFE_SCHEMES = %w[http https mailto tel].freeze
      # The tags and attributes HTML content keeps.
      TAGS = %w[p br h1 h2 h3 h4 h5 h6 ul ol li blockquote pre code hr strong b em i u s strike del sub sup a span
                table thead tbody tr th td colgroup col label input div].freeze
      ATTRIBUTES = %w[href target rel class data-type data-checked type checked start colspan rowspan].freeze
      # HTML tags and the class each takes.
      TAG_CLASSES = { "ol" => :ordered_list, "blockquote" => :blockquote, "hr" => :horizontal_rule, "pre" => :code_block,
                      "table" => :table, "tr" => :table_row, "td" => :table_cell, "th" => :table_header }.freeze
      BLOCKS = %w[p h1 h2 h3 h4 h5 h6 pre].freeze

      # content: the JSON (a Hash or a String) or HTML; nil is empty.
      # placeholder: the text an empty document shows.
      # task_label: the name of a to-do item's checkbox, with %{text}.
      def initialize(content, placeholder: nil, task_label: "Task item checkbox for %{text}")
        @content = content
        @placeholder = placeholder
        @task_label = task_label
      end

      # The JSON document, or nil when the content is HTML or blank.
      def json
        return @json if defined?(@json)

        @json = begin
          data = @content.is_a?(String) ? (JSON.parse(@content) if @content.lstrip.start_with?("{")) : @content
          data = data.to_h.deep_stringify_keys if data.respond_to?(:to_h) && !data.is_a?(String)
          data.is_a?(Hash) && data["type"] == "doc" ? data : nil
        rescue JSON::ParserError
          nil
        end
      end

      # The HTML content, or nil when the content is JSON or blank.
      def html = json || !@content.is_a?(String) || @content.strip.empty? ? nil : @content

      # Nothing but one empty paragraph: the placeholder shows.
      def empty?
        return text_of_html.strip.empty? && !html.to_s.match?(/<(?:hr|table|li|pre)\b/i) if html

        blocks = children(json)
        blocks.empty? || (blocks.size == 1 && blocks.first["type"] == "paragraph" && children(blocks.first).empty?)
      end

      # The words, as the editor counts them: the text with a space between
      # blocks and for each leaf, split on spaces.
      def words = text(" ").split(/ /, -1).count { _1 != "" }

      # The characters, as the editor counts them: the text with a space for
      # each leaf, in UTF-16 code units.
      def characters = text(nil).encode("UTF-16LE").bytesize / 2

      # The blocks, html_safe.
      def to_html
        return placeholder_paragraph if empty?
        return html_blocks if html

        safe_join(children(json).map { draw(_1) })
      end

      private

      def children(node) = Array(node&.fetch("content", nil)).grep(Hash)

      # ProseMirror's textBetween: a separator before every textblock but
      # the first, a space for each leaf that is not text.
      def text(separator)
        return text_of_html(separator) if html

        parts = []
        first = true
        walk = lambda do |node|
          type = node["type"]
          if type == "text"
            parts << node["text"].to_s
          elsif %w[hardBreak horizontalRule].include?(type)
            if type == "horizontalRule" && separator
              parts << separator unless first
              first = false
            end
            parts << " "
          else
            if separator && textblock?(type)
              parts << separator unless first
              first = false
            end
            children(node).each { walk.call(_1) }
          end
        end
        children(json).each { walk.call(_1) }
        parts.join
      end

      def textblock?(type) = %w[paragraph heading codeBlock].include?(type)

      def text_of_html(separator = " ")
        fragment = Nokogiri::HTML5.fragment(html.to_s)
        blocks = fragment.css(BLOCKS.join(", ")).map(&:text)
        blocks = [ fragment.text ] if blocks.empty?
        separator ? blocks.join(separator) : blocks.join
      end

      def placeholder_paragraph
        tag.p(tag.br(class: "ProseMirror-trailingBreak"), class: EMPTY, "data-placeholder": @placeholder.presence)
      end

      # One node, by its type.
      def draw(node)
        kids = -> { safe_join(children(node).map { draw(_1) }) }
        case node["type"]
        when "paragraph" then children(node).empty? ? tag.p(tag.br(class: "ProseMirror-trailingBreak")) : tag.p(kids.call)
        when "heading" then heading(node, kids)
        when "bulletList" then tag.ul(kids.call, class: CLASSES[:bullet_list])
        when "orderedList" then ordered_list(node, kids)
        when "listItem" then tag.li(kids.call, class: CLASSES[:list_item])
        when "taskList" then tag.ul(kids.call, class: CLASSES[:task_list], "data-type": "taskList")
        when "taskItem" then task_item(node, kids)
        when "blockquote" then tag.blockquote(kids.call, class: CLASSES[:blockquote])
        when "codeBlock" then code_block(node)
        when "horizontalRule" then tag.hr(class: CLASSES[:horizontal_rule])
        when "hardBreak" then tag.br
        when "table" then table(node, kids)
        when "tableRow" then tag.tr(kids.call, class: CLASSES[:table_row])
        when "tableHeader", "tableCell" then cell(node, kids)
        when "text" then text_node(node)
        else kids.call
        end
      end

      def heading(node, kids)
        level = node.dig("attrs", "level").to_i
        content_tag(:"h#{HEADINGS.cover?(level) ? level : 1}", children(node).empty? ? tag.br : kids.call)
      end

      def ordered_list(node, kids)
        start = node.dig("attrs", "start").to_i
        tag.ol(kids.call, class: CLASSES[:ordered_list], start: (start if start > 1))
      end

      # A to-do item: the checkbox in its label, the content beside it.
      def task_item(node, kids)
        checked = node.dig("attrs", "checked") == true
        words = children(node).map { |child| plain(child) }.join(" ").strip
        box = tag.label(tag.input(type: "checkbox", checked:, "aria-label": format(@task_label, text: words)) + tag.span,
                        contenteditable: "false")
        tag.li(safe_join([ box, tag.div(kids.call) ]), class: CLASSES[:task_item], "data-checked": checked.to_s)
      end

      def plain(node) = node["type"] == "text" ? node["text"].to_s : children(node).map { plain(_1) }.join

      # A code block, highlighted by rouge when the host bundles it.
      def code_block(node)
        source = children(node).map { _1["text"].to_s }.join
        language = node.dig("attrs", "language").presence
        tag.pre(tag.code(highlight(source, language), class: ("language-#{language}" if language)), class: CLASSES[:code_block])
      end

      def highlight(source, language)
        return source unless defined?(Poetry::Ui::CodeBlockHighlighter) && Poetry::Ui::CodeBlockHighlighter.available?

        name = language || guess(source)
        lines = Poetry::Ui::CodeBlockHighlighter.source_lines(source)
        safe_join(Poetry::Ui::CodeBlockHighlighter.highlight_lines(lines, language: name), "\n")
      end

      # The editor guesses a language the block does not name; so does
      # rouge here.
      def guess(source)
        Rouge::Lexer.guess(source:).tag
      rescue StandardError
        "plaintext"
      end

      def table(node, kids)
        columns = children(children(node).first).sum { [ _1.dig("attrs", "colspan").to_i, 1 ].max }
        cols = tag.colgroup(safe_join(Array.new(columns) { tag.col }))
        tag.table(cols + tag.tbody(kids.call), class: CLASSES[:table])
      end

      def cell(node, kids)
        header = node["type"] == "tableHeader"
        colspan = [ node.dig("attrs", "colspan").to_i, 1 ].max
        rowspan = [ node.dig("attrs", "rowspan").to_i, 1 ].max
        content_tag(header ? :th : :td, kids.call, class: CLASSES[header ? :table_header : :table_cell], colspan:, rowspan:)
      end

      # Text with its marks, the link outermost.
      def text_node(node)
        marks = Array(node["marks"]).grep(Hash).to_h { [ _1["type"], _1["attrs"] || {} ] }
        body = ERB::Util.html_escape(node["text"].to_s)
        body = tag.sup(body) if marks.key?("superscript")
        body = tag.sub(body) if marks.key?("subscript")
        body = tag.code(body, class: CLASSES[:code], spellcheck: "false") if marks.key?("code")
        body = tag.s(body) if marks.key?("strike")
        body = tag.u(body) if marks.key?("underline")
        body = tag.em(body) if marks.key?("italic")
        body = tag.strong(body) if marks.key?("bold")
        marks.key?("link") ? link(body, marks["link"]) : body
      end

      def link(body, attrs)
        href = safe_href(attrs["href"])
        tag.a(body, href:, target: (attrs["target"] || "_blank" if href), rel: ("noopener noreferrer nofollow" if href))
      end

      def safe_href(url)
        url = url.to_s.strip
        return if url.empty?
        return url if url.start_with?("/", "#", "?") && !url.start_with?("//")

        scheme = url[/\A([a-z][a-z0-9+.-]*):/i, 1]
        url if scheme && SAFE_SCHEMES.include?(scheme.downcase)
      end

      # HTML content: sanitized, then each node given the editor's class.
      def html_blocks
        fragment = Nokogiri::HTML5.fragment(sanitize(html, tags: TAGS, attributes: ATTRIBUTES))
        fragment.css("a").each { |a| safe_href(a["href"]) ? a["rel"] = "noopener noreferrer nofollow" : a.remove_attribute("href") }
        fragment.css("ul").each do |list|
          list["class"] = list["data-type"] == "taskList" ? CLASSES[:task_list] : CLASSES[:bullet_list]
        end
        fragment.css("li").each { |item| item["class"] = item.parent&.[]("data-type") == "taskList" ? CLASSES[:task_item] : CLASSES[:list_item] }
        fragment.css("code").each { |code| code["class"] = CLASSES[:code] unless code.parent&.name == "pre" }
        TAG_CLASSES.each { |name, key| fragment.css(name).each { _1["class"] = CLASSES[key] } }
        fragment.css("p:empty").each { _1.add_child(Nokogiri::XML::Node.new("br", fragment.document)) }
        fragment.to_html.html_safe # rubocop:disable Rails/OutputSafety -- sanitized above to the editor's tags
      end
    end
  end
end

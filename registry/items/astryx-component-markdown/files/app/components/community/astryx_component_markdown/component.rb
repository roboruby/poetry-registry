# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentMarkdown
    # Renders a Markdown string as Astryx components: headings on the
    # heading scale, paragraphs in the body type, nested bulleted and
    # numbered lists, read-only task lists, pipe tables with column
    # alignment in a grid, fenced code in the code block, quotes, rules,
    # images, links, inline code and citations to the sources the text
    # names. The text is read by the item's own parser, so it needs no
    # Markdown gem, and nothing in it reaches the page as markup: every
    # element is built here, every word escaped, and a link or image whose
    # address could run script renders as the text it was written as.
    #
    # Prose (headings, paragraphs, lists, quotes) is held to content_width:
    # (680px by default); tables and code reach the whole width, and scroll
    # in their own box when they need more. streaming: closes what the last
    # block of a reply still being written has left open, and fades in each
    # block as it arrives.
    #
    # Adapted from Astryx's Markdown (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Markdown/Markdown.tsx, parser.ts, headingProjection.ts
    # and url.ts at v0.7.22.
    #
    # @example Other words on the code blocks' Copy button
    #   <%= astryx_component_markdown(text: reply.text, copy_label: "Copy snippet", copied_label: "Copied!") %>
    # @example A reply
    #   <%= astryx_component_markdown(text: message.content) %>
    # @example Inside a transcript, with its sources
    #   <%= astryx_component_markdown(text: reply.text, density: :compact, heading_level_start: 3,
    #                                 sources: { "abc1" => { title: "Tokyo - Wikipedia", url: "https://en.wikipedia.org/wiki/Tokyo" } }) %>
    # @example Inline, inside a sentence
    #   <p>Status: <%= astryx_component_markdown(text: "**shipped** in `v2`", display: :inline) %></p>
    class Component < Poetry::Core::Component
      helper :astryx_component_markdown

      DISPLAYS = %i[block inline].freeze
      DENSITIES = %i[default compact].freeze
      CITATION_STYLES = %i[label number].freeze
      CONTENT_ALIGNS = %i[start center].freeze
      AUTOLINKS = %i[gfm].freeze
      HEADING_LEVELS = (1..6).freeze
      # The markers of a list nested 0, 1 and 2 deep (then again).
      BULLETS = %i[disc circle square].freeze
      NUMBERS = %i[decimal lower_alpha lower_roman].freeze
      # A column alignment of the delimiter row, as the table takes it.
      ALIGNS = { left: :start, center: :center, right: :end }.freeze
      # The prose width when content_width: is not given.
      DEFAULT_CONTENT_WIDTH = 680
      # What content_width: may hold as a string: a number and a unit.
      LENGTH = /\A(?:\d+(?:\.\d+)?|\.\d+)(?:px|rem|em|ch|%|vw|svw|dvw|cqw)\z/
      # What turns the prose width off, as a falsy contentWidth does.
      NO_WIDTH = [ nil, false, 0, :none, "none", "" ].freeze
      # A heading column's width floor, in ch: the longest cell over two
      # lines, the heading on one line up to 20, never under 4 or over 24.
      COLUMN_MIN_CH = 4
      COLUMN_MAX_CH = 24
      COLUMN_TARGET_LINES = 2
      HEADING_ONE_LINE_MAX_CH = 20
      # A fence's language as the code block takes it.
      LANGUAGE = /\A[\w+#.-]{1,40}\z/

      AGENT_RULES = [
        "Pass the Markdown as text:; never html_safe, raw or a Markdown gem in the view. Markup in the text never reaches the page.",
        "density: :compact and heading_level_start: 3 for a reply inside a chat or a card, so its # headings sit under the page's own.",
        "sources: is a Hash keyed by the ids the text cites as [id] or 【id】, each { title:, url:, icon: }; a citation is numbered in the order it first appears.",
        "While a reply streams, re-render it with the longer text and streaming: true (through a Turbo morph, so only new blocks fade in); render the finished reply without it.",
        "content_width: holds prose to a width (680px by default, a number of pixels or a CSS length, false for none); tables and code take the whole width.",
        "display: :inline renders the text's inline marks in a span inside a sentence; blocks need display: :block."
      ].freeze

      option :text, :string, doc: "The Markdown to render. Blank renders the empty container."
      option :display, :symbol, default: :block, doc: "block (a div of blocks) or inline (a span of the inline marks, inside a sentence)."
      option :density, :symbol, default: :default, doc: "The space between blocks: default or compact."
      option :heading_level_start, :integer, default: 1,
                                             doc: "The level a # heading renders at (1 to 6); deeper headings follow, none past h6."
      option :streaming, :boolean, default: false,
                                   doc: "The text is still being written: the last block's unfinished marks are closed, and new blocks fade in."
      option :sources, ActiveModel::Type::Value.new,
             doc: "Citation sources keyed by id: { \"id\" => { title:, url:, icon: } }. [id] and 【id】 in the text naming one become citations."
      option :citation_style, :symbol, default: :label, doc: "label (the source's title in a pill) or number (a numbered circle)."
      option :content_width, ActiveModel::Type::Value.new, default: DEFAULT_CONTENT_WIDTH,
                                                           doc: "The prose width: a number of pixels, a CSS length (\"40rem\", \"60ch\"), or false for none."
      option :content_align, :symbol, default: :start, doc: "start or center: where narrower prose sits in a wider container."
      option :autolink, :symbol, doc: "gfm links bare web and mail addresses in the text; unset leaves them as text."

      option :copy_label, :string, default: "Copy code", doc: "The words of a fenced code block's Copy button and its tooltip."
      option :copied_label, :string, default: "Copied", doc: "The button's name for two seconds after a copy."
      option :copy_failed_label, :string, default: "Failed to copy value to clipboard.", doc: "The button's name for two seconds after the clipboard refuses the write."

      validates :display, inclusion: { in: DISPLAYS }
      validates :density, inclusion: { in: DENSITIES }
      validates :heading_level_start, inclusion: { in: HEADING_LEVELS }
      validates :citation_style, inclusion: { in: CITATION_STYLES }
      validates :content_align, inclusion: { in: CONTENT_ALIGNS }
      validates :autolink, inclusion: { in: AUTOLINKS }, allow_nil: true

      part "astryx-component-markdown", "The root: a div with role=\"document\" (a span in the inline display) holding the blocks",
           states: {
             "data-display" => { condition: "always", values: DISPLAYS.map(&:to_s) },
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-content-align" => { condition: "always", values: CONTENT_ALIGNS.map(&:to_s) },
             "data-content-width" => "\"none\" when content_width: is off",
             "data-astryx-component-markdown-width" => "set with a content_width: other than 680, the name its <style> block is scoped to",
             "data-streaming" => "set when streaming: is true"
           }
      part "astryx-component-markdown-code", "The block holding a fenced code block (poetry_code_block)"
      part "astryx-component-markdown-list", "The block holding a list (astryx_component_list)"
      part "astryx-component-markdown-table", "The block holding a table (astryx_component_table), its container padding reset"
      part "astryx-component-markdown-image-block", "The block holding an image on a line of its own"
      part "astryx-component-markdown-image", "An image, at most the width of its block, with the element radius"
      part "astryx-component-markdown-missing-image", "An image with no address, written as [alt]"

      # Reads the parsed outline of a Markdown text: its top-level headings,
      # with the ids the rendered headings carry, for a table of contents.
      #
      # @param text [String] the Markdown
      # @return [Array<Hash>] { id:, label:, level: } for each, level being the Markdown depth
      def self.outline(text)
        Parser.headings(Parser.parse(text.to_s)).map { it.except(:node) }
      end

      # The blocks, or the inline marks, in the root, after the content
      # width's <style> block when it has one.
      # @api private
      def call
        if display == :inline
          return element_tag(:span, inline_nodes(Parser.parse_inline(source, **parse_options)), **root_attributes)
        end

        body = element_tag(:div, safe_join([ render_blocks(document), copy_parts ].compact), **root_attributes)
        safe_join([ width_style, body ].compact)
      end

      # The root's attributes: its role and the options the stylesheet reads.
      # @api private
      def root_attributes
        attrs = { "data-display" => display.to_s, "data-density" => density.to_s,
                  "data-content-align" => content_align.to_s }
        attrs["role"] = "document" unless display == :inline
        attrs["data-content-width"] = "none" if width_value.nil?
        attrs["data-astryx-component-markdown-width"] = width_scope if custom_width?
        attrs["data-streaming"] = "" if streaming
        attrs.merge!(copy_wiring) if display == :block
        super(attrs)
      end

      private

      # The code block restyle's opt-in controller, on the root: it names
      # every Copy button inside and gives it its tooltip and the words it
      # shows after a click.
      def copy_wiring
        controller = "community--astryx-component-code-block"
        { "data-controller" => controller,
          "data-#{controller}-copied-value" => copied_label,
          "data-#{controller}-failed-value" => copy_failed_label }
      end

      # The tooltip and the cross the controller copies onto each Copy
      # button, written once when the text holds a fenced block.
      def copy_parts
        return unless code_in?(document)

        tooltip = render(Poetry::Ui::Tooltip::Component.new(side_offset: 4, delay_duration: 200, content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(compose: true) { |wiring| tag.span(**wiring) }
          copy_label
        end
        cross = render(Poetry::Ui::Icon::Component.new(name: :x))
        tag.template(safe_join([ tooltip, cross ]), data: { "community--astryx-component-code-block-target": "parts" })
      end

      def code_in?(nodes)
        nodes.any? { |node| node[:type] == :code || code_in?(Array(node[:children]).select { it.is_a?(Hash) }) }
      end

      # The text as UTF-8: bytes that name no encoding are read as UTF-8,
      # and what is no character becomes the replacement character.
      def source
        @source ||= begin
          given = text.to_s
          given = given.dup.force_encoding(Encoding::UTF_8) if given.encoding == Encoding::BINARY
          given = given.encode(Encoding::UTF_8, invalid: :replace, undef: :replace).scrub
          streaming ? Poetry::Ui::MarkdownTail.close(given) : given
        end
      end

      def document = @document ||= Parser.parse(source, **parse_options)

      def parse_options = { source_ids: source_map&.keys, autolink: autolink }

      # The sources by id, each a Hash with symbol keys.
      def source_map
        return @source_map if defined?(@source_map)

        @source_map = if sources.respond_to?(:to_h) && sources.present?
          sources.to_h.to_h { |id, value| [ id.to_s, (value.respond_to?(:to_h) ? value.to_h : {}).transform_keys(&:to_sym) ] }
        end
      end

      # The ids of the top-level headings, by heading.
      def heading_ids
        @heading_ids ||= Parser.headings(document).each_with_object({}.compare_by_identity) do |heading, ids|
          ids[heading[:node]] = heading[:id]
        end
      end

      # --- blocks --------------------------------------------------------------

      def render_blocks(nodes, list_depth = 0)
        safe_join(nodes.filter_map { render_block(it, list_depth) })
      end

      def render_block(node, list_depth)
        case node[:type]
        when :heading then heading_block(node)
        when :paragraph then paragraph_block(node)
        when :code then code_block(node)
        when :blockquote then quote_block(node, list_depth)
        when :list then list_block(node, list_depth)
        when :table then table_block(node)
        when :rule then rule_block
        when :image then image_block(node)
        end
      end

      def block_data(kind, **more) = { astryx_component_markdown_block: kind, **more }

      def heading_block(node)
        level = [ node[:depth] + heading_level_start - 1, 6 ].min
        major = node[:depth] <= 3 ? "major" : "minor"
        heading = Community::AstryxComponentHeading::Component.new(
          level:, id: heading_ids[node], data: block_data("heading", astryx_component_markdown_heading: major)
        )
        render(heading) { inline_nodes(node[:children]) }
      end

      # A paragraph is a div with the paragraph role, in the root's type, so
      # a paragraph inside a quote takes the quote's colour.
      def paragraph_block(node)
        paragraph = Community::AstryxComponentText::Component.new(
          as: :div, display: :block, type: :inherit, color: :inherit, role: "paragraph", data: block_data("paragraph")
        )
        render(paragraph) { inline_nodes(node[:children]) }
      end

      # Fenced code in the code block, its lines wrapping, with the
      # language (or the diff it reads as) in the header.
      def code_block(node)
        language, diff = fence_language(node[:lang])
        title = code_title(language, diff)
        lexer = language.match?(LANGUAGE) && language != "plaintext" ? language : "text"
        block = Poetry::Ui::CodeBlock::Component.new(code: node[:value], language: lexer, wrap: true, diff:)
        inner = render(block) do |code|
          code.with_title { title } if title
          nil
        end
        element_tag(:div, inner, **element_attributes(:code, { "data-astryx-component-markdown-block" => "code" }))
      end

      # The original's reading of a fence: diff is a diff of plain text,
      # diff-<language> a diff of that language.
      def fence_language(info)
        value = info.to_s.strip
        return [ "plaintext", true ] if value == "diff"
        return [ value.delete_prefix("diff-"), true ] if value.match?(/\Adiff-.+/)

        [ value.presence || "plaintext", false ]
      end

      def code_title(language, diff)
        return (language == "plaintext" ? "diff" : "#{language} diff") if diff

        language unless language == "plaintext"
      end

      def quote_block(node, list_depth)
        inner = render_blocks(node[:children], list_depth)
        return if inner.blank?

        render(Community::AstryxComponentBlockquote::Component.new(data: block_data("quote"))) { inner }
      end

      # A list whose items are all tasks with nothing but a paragraph is a
      # task list: checkboxes in place of the markers, named "Task list".
      # Other lists mark each row by how deep the list sits; a task item
      # among them puts its checkbox in its marker's place.
      def list_block(node, list_depth)
        items = node[:children].reject { it[:children].empty? }
        return if items.empty?

        tasks = items.all? { |item| !item[:checked].nil? && item[:children].all? { it[:type] == :paragraph } }
        marker = (node[:ordered] ? NUMBERS : BULLETS)[list_depth % 3]
        options = { list_style: tasks ? :none : marker, density: :compact, edge: :flush }
        options[:start] = node[:start] if node[:ordered] && !tasks
        options[:aria] = { label: task_list_label } if tasks
        rows = render(Community::AstryxComponentList::Component.new(**options)) do |list|
          safe_join(items.map { list_row(list, it, list_depth) })
        end
        element_tag(:div, rows, **element_attributes(:list, { "data-astryx-component-markdown-block" => "list" }))
      end

      # A row: an item of one paragraph shows its inline marks, any other
      # its blocks; a task's checkbox is named by its first paragraph.
      def list_row(list, item, list_depth)
        children = item[:children]
        inline = children.size == 1 && children.first[:type] == :paragraph
        rich = inline ? inline_nodes(children.first[:children]) : render_blocks(children, list_depth + 1)
        first_paragraph = children.find { it[:type] == :paragraph }
        name = first_paragraph ? Parser.plain_text(first_paragraph[:children]).strip : ""
        task = { true => :checked, false => :unchecked }[item[:checked]]
        list.item(label: name.presence || task_list_label, task:) { rich }
      end

      # A table in the grid's rules, each heading at least as wide as its
      # column's floor, the cells aligned as the delimiter row says.
      def table_block(node)
        header, *rows = node[:rows]
        floors = column_floors(node[:rows])
        aligns = node[:align].map { ALIGNS[it] }
        inner = render(Community::AstryxComponentTable::Component.new(dividers: :grid)) do |table|
          heads = table.header do
            table.row do
              safe_join(header.each_with_index.map do |cell, index|
                table.header_cell(align: aligns[index], data: { astryx_component_markdown_min_ch: floors[index] }) { inline_nodes(cell) }
              end)
            end
          end
          body = (table.body { safe_join(rows.map { |row| table_row(table, row, aligns) }) } if rows.any?)
          safe_join([ heads, body ].compact)
        end
        element_tag(:div, inner, **element_attributes(:table, { "data-astryx-component-markdown-block" => "table" }))
      end

      def table_row(table, row, aligns)
        table.row do
          safe_join(row.each_with_index.map { |cell, index| table.cell(align: aligns[index]) { inline_nodes(cell) } })
        end
      end

      # The original's floors: the longest cell of a column over two lines,
      # its heading on one line up to 20ch, between 4ch and 24ch.
      def column_floors(rows)
        header = rows.first
        header.each_index.map do |index|
          longest = rows.map { text_length(it[index] || []) }.max
          floor = [ COLUMN_MIN_CH, (longest / COLUMN_TARGET_LINES.to_f).ceil, [ text_length(header[index]), HEADING_ONE_LINE_MAX_CH ].min ].max
          [ floor, COLUMN_MAX_CH ].min
        end
      end

      # The characters a cell shows: text, code and alt text, one for a
      # break or a citation.
      def text_length(nodes)
        nodes.sum do |node|
          case node[:type]
          when :text, :code then node[:value].length
          when :image then node[:alt].length
          when :break, :citation then 1
          else text_length(node[:children] || [])
          end
        end
      end

      def rule_block
        render(Poetry::Ui::Separator::Component.new(decorative: false, data: block_data("rule")))
      end

      def image_block(node)
        element_tag(:div, image(node), **element_attributes(:image_block, { "data-astryx-component-markdown-block" => "image" }))
      end

      # --- inline --------------------------------------------------------------

      def inline_nodes(nodes)
        safe_join(nodes.map { inline_node(it) })
      end

      def inline_node(node)
        case node[:type]
        when :text then node[:value]
        when :strong then content_tag(:strong, inline_nodes(node[:children]))
        when :emphasis then content_tag(:em, inline_nodes(node[:children]))
        when :delete then content_tag(:del, inline_nodes(node[:children]))
        when :code then render(Community::AstryxComponentCode::Component.new) { node[:value] }
        when :link then link(node)
        when :image then image(node)
        when :break then tag.br
        when :citation then citation(node[:source_id])
        end
      end

      # A link opens a web address in a new tab, as the original does; an
      # empty address is text, and a link with no text shows its address.
      def link(node)
        words = inline_nodes(node[:children])
        return content_tag(:span, words) if node[:url].empty?

        words = node[:url] if words.blank?
        target = "_blank" if node[:url].match?(%r{\Ahttps?://}i)
        render(Community::AstryxComponentLink::Component.new(href: node[:url], underline: true, type: :inherit, target:)) { words }
      end

      def image(node)
        if node[:url].empty?
          return element_tag(:span, "[#{node[:alt]}]", **element_attributes(:missing_image))
        end

        element_tag(:img, **element_attributes(:image, { "src" => node[:url], "alt" => node[:alt] }))
      end

      # Citations are numbered in the order they first appear.
      def citation(id)
        numbers = (@citation_numbers ||= {})
        number = numbers[id] ||= numbers.size + 1
        source = source_map.fetch(id, {})
        source = { title: id }.merge(source.compact_blank)
        render(Community::AstryxComponentCitation::Component.new(number:, source:, variant: citation_style))
      end

      def task_list_label = t("community.astryx_component_markdown.task_list", default: "Task list")

      # --- the content width ---------------------------------------------------

      # The prose width as CSS: pixels for a number, the string as given
      # when it is a number and a unit, nil for none. A value that is not a
      # length is refused, logged, and the default width stands.
      def width_value
        return @width_value if defined?(@width_value)

        @width_value = case content_width
        when *NO_WIDTH then nil
        when Integer then content_width.positive? ? "#{content_width}px" : refuse
        when Float then content_width.finite? && content_width.positive? ? "#{content_width.to_s.delete_suffix(".0")}px" : refuse
        when String, Symbol then content_width.to_s.strip.then { it.match?(LENGTH) ? it : refuse }
        else refuse
        end
      end

      def custom_width? = !width_value.nil? && width_value != "#{DEFAULT_CONTENT_WIDTH}px"

      # Named for the width, so two documents with one width share a name.
      def width_scope = @width_scope ||= Digest::SHA256.hexdigest(width_value)[0, 12]

      # The width's <style> block, scoped to the root. The value matched
      # LENGTH (digits, a point and a unit), so it cannot leave the rule.
      def width_style
        return unless custom_width?

        sheet = "[data-astryx-component-markdown-width=\"#{width_scope}\"] { " \
                "--astryx-component-markdown-prose-width: #{width_value}; " \
                "--astryx-component-markdown-block-width: min(#{width_value}, 100%); }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- the value is held to LENGTH
      end

      def refuse
        Rails.logger.warn("astryx_component_markdown refused content_width: #{content_width.inspect[0, 80]} " \
                          "(a number of pixels, a CSS length such as \"40rem\", or false)")
        "#{DEFAULT_CONTENT_WIDTH}px"
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in (a broadcast rendered in a
      # job).
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end

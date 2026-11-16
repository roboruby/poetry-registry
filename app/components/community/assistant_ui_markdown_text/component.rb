# frozen_string_literal: true

require "nokogiri"

module Community
  module AssistantUiMarkdownText
    # An assistant message's text part, its Markdown rendered on the server
    # with the original's classes on every element: headings, paragraphs,
    # links, blockquotes, lists, rules, GFM tables in a scroller, and fenced
    # code under a header naming the language with a Copy button. While the
    # part is running a dot pulses after the last thing written.
    #
    # Commonmarker or Redcarpet renders when the host bundles one (GFM
    # tables, strikethrough, autolinks); otherwise a small built-in renderer
    # covers what assistant replies use (ATX headings, paragraphs, emphasis,
    # strong, strike, inline code, links, images, fenced code, nested ul/ol,
    # blockquotes, rules, pipe tables). Either way raw HTML never passes:
    # only known elements and attributes survive, and every href and src
    # goes through Community::AssistantUiElementsHrefHelper.safe_href.
    #
    # The part is a hash, symbol or string keys:
    #   { id:, type: "text", text:, status: "running" | "complete" | "error" }
    # With an id: the root is "part_<id>", so a Turbo Stream can replace it
    # as the text grows and the server flips its data-status.
    #
    # Adapted from assistant-ui's markdown-text (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A text part in a message
    #   <%= assistant_ui_markdown_text(part: part) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_markdown_text

      AGENT_RULES = [
        "part: is a text part {id:, type: \"text\", text:, status:}, symbol or string keys; or pass text: alone.",
        "status \"running\" shows the streaming dot; the host streams by replacing part_<id> with the longer text."
      ].freeze

      option :part, ActiveModel::Type::Value.new, doc: "The text part, a hash with symbol or string keys."
      option :text, :string, doc: "The Markdown, when there is no part."

      part "assistant-ui-markdown-text", "The Markdown root; \"part_<id>\" when the part has an id",
           states: { "data-status" => { condition: "the part's status", values: %w[running complete error] } }
      part "assistant-ui-markdown-text-code-header", "The bar above a code block: language and Copy",
           states: { "data-copied" => { condition: "a beat after Copy", values: %w[true] } }
      part "assistant-ui-markdown-text-code-header-language", "The code block's language"

      CLASSED = %w[h1 h2 h3 h4 h5 h6 p a blockquote ul ol hr table th td tr li strong sup pre].freeze
      ALLOWED = (CLASSED + %w[em del s code img br thead tbody section]).freeze
      ATTRIBUTES = { "a" => %w[href title], "img" => %w[src alt title], "th" => %w[align], "td" => %w[align],
                     "ol" => %w[start] }.freeze
      GFM = { extension: { strikethrough: true, table: true, autolink: true, footnotes: true, tagfilter: true, header_ids: nil },
              render: { unsafe: false, hardbreaks: false } }.freeze

      def root_attributes
        attrs = {}
        attrs["id"] = "part_#{source[:id]}" if source[:id].present?
        status = source[:status].presence || ("complete" if source[:id].present?)
        attrs["data-status"] = status if status
        super(attrs)
      end

      def call
        element_tag(:div, **root_attributes) { body }
      end

      private

      def source = @source ||= (part || { text: text }).to_h.with_indifferent_access

      # Plain HTML from whichever renderer is there, then one pass that
      # keeps known elements, adds the classes and the code headers.
      def body
        markdown = source[:text].to_s
        return "".html_safe if markdown.strip.empty?

        headers = []
        fragment = Nokogiri::HTML5.fragment(to_plain_html(markdown))
        decorate(fragment, headers)
        fragment.to_html.gsub(/<aui-code-header i="(\d+)"><\/aui-code-header>/) { headers[$1.to_i] }.html_safe
      end

      def to_plain_html(markdown)
        if defined?(::Commonmarker)
          return ::Commonmarker.to_html(markdown, options: GFM, plugins: { syntax_highlighter: nil })
        elsif defined?(::Redcarpet)
          renderer = ::Redcarpet::Render::HTML.new(escape_html: true)
          return ::Redcarpet::Markdown.new(renderer, tables: true, fenced_code_blocks: true, strikethrough: true,
                                                     autolink: true, no_intra_emphasis: true).render(markdown)
        end
        blocks(markdown.delete("\u0000-\u0002").gsub("\t", "    ").split("\n"))
      rescue ArgumentError, NoMethodError, TypeError
        blocks(markdown.delete("\u0000-\u0002").gsub("\t", "    ").split("\n"))
      end

      def decorate(node, headers)
        node.children.to_a.each do |child|
          if child.element? && ALLOWED.include?(child.name)
            language = code_language(child) if child.name == "pre"
            decorate(child, headers)
            restyle(child, headers, language)
          elsif child.element?
            decorate(child, headers)
            child.replace(child.children)
          elsif !child.text?
            child.remove
          end
        end
      end

      def restyle(el, headers, language)
        align = el["align"] || el["style"].to_s[/text-align:\s*(\w+)/, 1]
        keep = ATTRIBUTES.fetch(el.name, [])
        el.attribute_nodes.each { |attr| attr.remove unless keep.include?(attr.name) }
        el["align"] = align if align && %w[th td].include?(el.name)
        %w[href src].each do |key|
          next unless el[key]

          (href = Community::AssistantUiElementsHrefHelper.safe_href(el[key])) ? el[key] = href : el.remove_attribute(key)
        end
        return el.remove if el.name == "img" && !el["src"]

        el["class"] = css(:inline_code) if el.name == "code" && el.parent&.name != "pre"
        el.children.find { _1.name == "code" }&.[]=("class", "language-#{language}") if language.present?
        el["class"] = css(el.name.to_sym) if CLASSED.include?(el.name)
        el.wrap(%(<div class="#{css(:table_wrapper)}" tabindex="0" role="region" aria-label="Table"></div>)) if el.name == "table"
        return unless el.name == "pre"

        # A long line scrolls the block sideways, so the keyboard has to reach it.
        el["tabindex"] = "0"
        el["role"] = "region"
        el["aria-label"] = "Code"
        headers << code_header(language, el.text.chomp)
        el.add_previous_sibling(%(<aui-code-header i="#{headers.size - 1}"></aui-code-header>))
      end

      # Commonmarker writes <pre lang>, the built-in and markdown-it
      # language-*, Redcarpet the bare name.
      def code_language(pre)
        code = pre.at_css("code")
        pre["lang"].presence || code&.[]("class").to_s.split.first.to_s.delete_prefix("language-")
      end

      def code_header(language, code)
        attrs = { "data-controller" => "poetry--core--clipboard-text",
                  "data-poetry--core--clipboard-text-text-value" => code,
                  "data-poetry--core--clipboard-text-message-value" => "Copied" }
        element_tag(:div, **element_attributes(:code_header, attrs)) do
          safe_join([ element_tag(:span, language, **element_attributes(:code_header_language)), copy_button(code) ])
        end
      end

      def copy_button(code)
        button = Community::AssistantUiTooltipIconButton::Component.new(
          tooltip: "Copy", disabled: code.empty?, data: { action: "poetry--core--clipboard-text#copy" })
        render(button) do
          safe_join([ render(Poetry::Ui::Icon::Component.new(name: :copy, class: css(:copy_icon), data: { slot: "assistant-ui-markdown-text-copy-icon" })),
                      render(Poetry::Ui::Icon::Component.new(name: :check, class: css(:check_icon), data: { slot: "assistant-ui-markdown-text-check-icon" })) ])
        end
      end

      # --- the built-in renderer: plain, escaped HTML -----------------------

      FENCE = /\A {0,3}(`{3,}|~{3,})\s*([^`\s]*)/
      HEADING = /\A {0,3}(\#{1,6})(?:[ \t]+(.*?))?(?:[ \t]+#+)?[ \t]*\z/
      RULE = /\A {0,3}([-*_])(?:[ \t]*\1){2,}[ \t]*\z/
      QUOTE = /\A {0,3}> ?/
      ITEM = /\A( {0,3})([-*+]|\d{1,9}[.)])( +|\z)/
      DELIMITER = /\A *\|? *:?-+:? *(\| *:?-+:? *)*\|? *\z/

      def blocks(lines, tight: false)
        out = []
        i = 0
        while i < lines.size
          line = lines[i]
          if line.strip.empty?
            i += 1
          elsif (m = line.match(FENCE))
            i, html = fenced(lines, i, m)
            out << html
          elsif (m = line.match(HEADING))
            out << "<h#{m[1].size}>#{inline(m[2].to_s)}</h#{m[1].size}>"
            i += 1
          elsif line.match?(RULE)
            out << "<hr>"
            i += 1
          elsif line.match?(QUOTE)
            quoted = []
            (quoted << lines[i].sub(QUOTE, "")) && i += 1 while i < lines.size && lines[i].match?(QUOTE)
            out << "<blockquote>#{blocks(quoted)}</blockquote>"
          elsif table?(lines, i)
            i, html = table(lines, i)
            out << html
          elsif (m = line.match(ITEM))
            i, html = list(lines, i, m)
            out << html
          else
            para = []
            (para << lines[i]) && i += 1 while i < lines.size && !lines[i].strip.empty? && !block_start?(lines, i)
            html = inline(para.join("\n").strip)
            out << (tight ? html : "<p>#{html}</p>")
          end
        end
        out.join("\n")
      end

      def block_start?(lines, i)
        line = lines[i]
        [ FENCE, HEADING, RULE, QUOTE, ITEM ].any? { line.match?(_1) } || table?(lines, i)
      end

      def fenced(lines, i, match)
        close = /\A {0,3}#{Regexp.escape(match[1][0])}{#{match[1].size},}\s*\z/
        code = []
        i += 1
        (code << lines[i]) && i += 1 while i < lines.size && !lines[i].match?(close)
        language = match[2].empty? ? "" : %( class="language-#{ERB::Util.h(match[2])}")
        [ i + 1, "<pre><code#{language}>#{ERB::Util.h(code.join("\n"))}\n</code></pre>" ]
      end

      def cells(line) = line.strip.delete_prefix("|").delete_suffix("|").split(/(?<!\\)\|/).map(&:strip)

      def table?(lines, i)
        lines[i].include?("|") && lines[i + 1].to_s.match?(DELIMITER) && lines[i + 1].include?("-") &&
          cells(lines[i]).size == cells(lines[i + 1]).size
      end

      def table(lines, i)
        aligns = cells(lines[i + 1]).map do |cell|
          { [ true, true ] => "center", [ false, true ] => "right" }[[ cell.start_with?(":"), cell.end_with?(":") ]]
        end
        row = lambda do |line, tag|
          cols = cells(line)
          "<tr>" + aligns.each_with_index.map do |align, n|
            "<#{tag}#{%( align="#{align}") if align}>#{inline(cols[n].to_s)}</#{tag}>"
          end.join + "</tr>"
        end
        head = row.(lines[i], "th")
        i += 2
        rows = []
        (rows << row.(lines[i], "td")) && i += 1 while i < lines.size && lines[i].include?("|") && !lines[i].strip.empty?
        body = rows.any? ? "<tbody>#{rows.join}</tbody>" : ""
        [ i, "<table><thead>#{head}</thead>#{body}</table>" ]
      end

      def list(lines, i, first)
        ordered = first[2].match?(/\d/)
        items = []
        loose = false
        while i < lines.size && (m = lines[i].match(ITEM)) && m[2].match?(/\d/) == ordered
          width = m[0].size
          body = [ lines[i][width..].to_s ]
          i += 1
          while i < lines.size
            line = lines[i]
            if line.strip.empty?
              following = lines[(i + 1)..].find { !_1.strip.empty? }
              break unless following && following[/\A */].size >= width

              loose = true unless following.match?(ITEM)
              body << ""
            elsif line[/\A */].size >= width then body << line[width..]
            elsif !body.last.to_s.strip.empty? && !block_start?(lines, i) then body << line.strip
            else break
            end
            i += 1
          end
          loose ||= i < lines.size && lines[i - 1].to_s.strip.empty?
          items << body
        end
        tag = ordered ? "ol" : "ul"
        start = first[2].to_i
        open = ordered && start != 1 ? %(<ol start="#{start}">) : "<#{tag}>"
        [ i, open + items.map { "<li>#{blocks(_1, tight: !loose)}</li>" }.join + "</#{tag}>" ]
      end

      # Escapes first; code spans, backslash escapes and finished links wait
      # in a stash so later patterns never reach inside them.
      def inline(text)
        stash = []
        hold = ->(html) { (stash << html) && "\u0001#{stash.size - 1}\u0002" }
        s = text.gsub(/(`+)(.+?)\1/m) { hold.(%(<code>#{ERB::Util.h($2.strip)}</code>)) }
        s = s.gsub(/\\([!-\/:-@\[-`{-~])/) { hold.(ERB::Util.h($1)) }
        s = ERB::Util.h(s).to_str
        s = s.gsub(/!\[([^\]]*)\]\(((?:[^()\s]|\([^()\s]*\))+)(?: &quot;([^&]*)&quot;)?\)/) { hold.(%(<img src="#{$2}" alt="#{$1}">)) }
        s = s.gsub(/\[([^\]]+)\]\(((?:[^()\s]|\([^()\s]*\))+)(?: &quot;([^&]*)&quot;)?\)/) { hold.(%(<a href="#{$2}">#{emphasis($1)}</a>)) }
        s = s.gsub(/&lt;((?:https?:\/\/|mailto:)[^\s&]+)&gt;/) { hold.(%(<a href="#{$1}">#{$1}</a>)) }
        s = s.gsub(%r{(?<![\w/"=])(https?://[^\s<\u0001]*[^\s<\u0001.,;:!?)\]'"])}) { hold.(%(<a href="#{$1}">#{$1}</a>)) }
        s = emphasis(s).gsub(/(?: {2,}|\\)\n/, "<br>\n")
        s = s.gsub(/\u0001(\d+)\u0002/) { stash[$1.to_i] } while s.include?("\u0001")
        s
      end

      def emphasis(s)
        s.gsub(/(\*\*|__)(?=\S)(.+?)(?<=\S)\1/) { "<strong>#{$2}</strong>" }
         .gsub(/~~(?=\S)(.+?)(?<=\S)~~/) { "<del>#{$1}</del>" }
         .gsub(/\*(?=\S)(.+?)(?<=\S)\*|(?<![\w])_(?=\S)(.+?)(?<=\S)_(?![\w])/) { "<em>#{$1 || $2}</em>" }
      end
    end
  end
end

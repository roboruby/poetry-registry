# frozen_string_literal: true

require "nokogiri"

module Community
  module AstryxComponentMarkdown
    # The Markdown the component renders, read on the server into a tree of
    # plain hashes, the way the original's own parser reads it: ATX
    # headings, paragraphs, fenced code, block quotes (with lazy
    # continuation), bulleted and numbered lists (nested, with task items),
    # pipe tables with column alignment, thematic breaks and standalone
    # images; inside them emphasis and strong paired by CommonMark's
    # delimiter rules, strikethrough, code spans, links, images, hard
    # breaks, backslash escapes, character references, citations ([id] and
    # 【id】 for a known source) and, with autolink: :gfm, bare and bracketed
    # web and mail addresses.
    #
    # Nothing in the text becomes markup: every node holds text, and a link
    # or image destination is kept only when the original's rule allows it
    # (no javascript:, vbscript: or data: of any kind); a refused one stays
    # as the text it was written as.
    #
    # Block nodes: { type: :heading, depth:, children: }, { type: :paragraph,
    # children: }, { type: :code, lang:, value: }, { type: :blockquote,
    # children: }, { type: :list, ordered:, start:, children: [{ type:
    # :list_item, checked:, children: }] }, { type: :table, align:, rows: },
    # { type: :rule }, { type: :image, url:, alt: }. Inline nodes: :text
    # (value:), :strong, :emphasis, :delete, :link (url:, children:), :code
    # (value:), :image (url:, alt:), :break, :citation (source_id:).
    #
    # Adapted from Astryx's Markdown parser (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Markdown/parser.ts, url.ts and headingProjection.ts
    # at v0.7.22.
    module Parser
      FENCE = /\A( {0,3})(`{3,}|~{3,})/
      CLOSING_FENCE = /\A {0,3}(`{3,}|~{3,})[ \t]*\z/
      HEADING = /\A {0,3}(\#{1,6}) +(.*)\z/
      HEADING_START = /\A {0,3}\#{1,6} /
      QUOTE = /\A {0,3}>/
      QUOTE_PREFIX = /\A {0,3}>[ \t]?/
      BULLET = /\A {0,9}[-*+] /
      ORDERED = /\A {0,9}\d+[.)] /
      ORDERED_ONE = /\A {0,9}0*1[.)] /
      TASK = /\A\[([ xX])\] (.*)\z/m
      STANDALONE_IMAGE = /\A!\[([^\]]*)\]\(([^)]+)\)/
      DELIMITER_CELL = /\A:?-+:?\z/
      # A destination and an optional title inside a link's parentheses.
      DESTINATION = /\A\s*(?:<((?:[^<>\n\\]|\\.)*)>|([^\s<]\S*?))(?:\s+(?:"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|\((?:[^()\\]|\\.)*\)))?\s*\z/m
      ASCII_PUNCTUATION = /\A[!-\/:-@\[-`{-~]\z/
      WHITESPACE = /\A[\t\n\f\r\p{Zs}]\z/
      PUNCTUATION = /\A[\p{P}\p{S}]\z/
      # Where a run of plain text stops: a character that may start syntax.
      SPECIAL = "*_~`[!\\\n【&"
      REFERENCE = /\A&(?:#[xX]\h{1,6}|#\d{1,7}|[A-Za-z][A-Za-z0-9]{1,31});/
      MAX_EMPHASIS_DEPTH = 100
      # Autolinks (autolink: :gfm), as the original's GFM pass reads them.
      ANGLE_URL = /<([a-zA-Z][a-zA-Z0-9+.-]*:[^<>\s]*)>/
      ANGLE_EMAIL = /<([A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+)>/
      URL_LITERAL = %r{https?://[^\s<]+}
      WWW_LITERAL = /www\.[^\s<]+/
      BARE_EMAIL = /(?<![A-Za-z0-9._%+@-])[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+/
      TRAILING_PUNCTUATION = "?!.,:*_~"
      URL_CONTINUATION = /[A-Za-z0-9\/=]/

      module_function

      # The document's blocks.
      #
      # @param text [String] the Markdown
      # @param source_ids [Array<String>, nil] the citation sources [id] and 【id】 may name
      # @param autolink [Symbol, nil] :gfm links bare addresses
      # @return [Array<Hash>]
      def parse(text, source_ids: nil, autolink: nil)
        blocks(lines_of(text), options(source_ids, autolink))
      end

      # The text as inline content alone, for the inline display.
      # @return [Array<Hash>]
      def parse_inline(text, source_ids: nil, autolink: nil)
        inline(clean(text), options(source_ids, autolink))
      end

      # The plain text of inline nodes, as an outline or a checkbox's name
      # reads it: code and alt text count, citations and breaks do not.
      # @return [String]
      def plain_text(nodes)
        nodes.sum("") do |node|
          case node[:type]
          when :text, :code then node[:value]
          when :strong, :emphasis, :delete, :link then plain_text(node[:children])
          when :image then node[:alt]
          else ""
          end
        end
      end

      # The ids and outline of the document's top-level headings, as the
      # original's headingProjection.ts names them: each heading's plain
      # text, slugged, numbered from -1 when it repeats.
      # @return [Array<Hash>] { node:, id:, label:, level: } for each
      def headings(blocks)
        counts = Hash.new(0)
        blocks.select { _1[:type] == :heading }.map do |heading|
          label = plain_text(heading[:children]).strip
          base = slugify(label).presence || "section"
          count = counts[base]
          counts[base] += 1
          { node: heading, id: count.zero? ? base : "#{base}-#{count}", label: label, level: heading[:depth] }
        end
      end

      # The original's slug: lower case, quotes dropped, every other run of
      # characters outside a-z and 0-9 one hyphen, none at either end.
      def slugify(value)
        value.to_s.strip.downcase.delete("'\"").gsub(/[^a-z0-9]+/, "-").gsub(/\A-+|-+\z/, "")
      end

      # Whether a destination is one the original keeps: not javascript:,
      # vbscript: or any data: URL, read without control characters and
      # with the spaces after a scheme's colon dropped.
      def safe_url?(url)
        comparable = normalized_url(url).downcase.sub(/\A([a-z][a-z\d+.-]*:) +/, '\1')
        !comparable.start_with?("javascript:", "vbscript:", "data:")
      end

      # A destination without control characters or outer whitespace.
      def normalized_url(url) = url.to_s.gsub(/[\x00-\x1f\x7f]/, "").strip

      # --- blocks ------------------------------------------------------------

      def options(source_ids, autolink)
        ids = source_ids&.map(&:to_s)
        { source_ids: ids.presence && ids.to_set, autolink: autolink&.to_sym == :gfm, depth: 0 }
      end

      def clean(text) = text.to_s.gsub(/\r\n?/, "\n").tr("\u0000", "�")

      def lines_of(text) = clean(text).split("\n", -1)

      def nested(opts) = opts.merge(depth: opts[:depth] + 1)

      def blocks(lines, opts)
        out = []
        index = 0
        while index < lines.size
          line = lines[index]
          if line.strip.empty?
            index += 1
          elsif (match = FENCE.match(line))
            node, index = fenced(lines, index, match, opts)
            out << node
          elsif (match = HEADING.match(line))
            text = match[2].sub(/(?:\A|[ \t]+)#+[ \t]*\z/, "").strip
            out << { type: :heading, depth: match[1].size, children: inline(text, opts) } unless text.empty?
            index += 1
          elsif rule?(line)
            out << { type: :rule }
            index += 1
          elsif (image = standalone_image(line, opts))
            out << image
            index += 1
          elsif index + 1 < lines.size && line.include?("|") && delimiter_row?(lines[index + 1])
            node, index = table(lines, index, opts)
            out << node
          elsif QUOTE.match?(line)
            node, index = blockquote(lines, index, opts)
            out << node
          elsif BULLET.match?(line) || ORDERED.match?(line)
            node, index = list(lines, index, !BULLET.match?(line), opts)
            out << node
          else
            node, index = paragraph(lines, index, opts)
            out << node
          end
        end
        out
      end

      # A fence's code runs to a closing fence of its character at least as
      # long, or to the end; each line loses the opening fence's indentation.
      def fenced(lines, index, match, opts)
        indent = match[1].size
        fence = match[2]
        info = lines[index][match[0].size..].to_s.strip
        code = []
        index += 1
        while index < lines.size && !closes_fence?(lines[index], fence)
          code << lines[index].sub(/\A {0,#{indent}}/, "")
          index += 1
        end
        code.pop if index >= lines.size && opts[:depth].zero? && code.any? && lines.last == ""
        [ { type: :code, lang: info[/\A\S+/], value: code.join("\n") }, index + 1 ]
      end

      def closes_fence?(line, fence)
        closer = CLOSING_FENCE.match(line)
        closer && closer[1].start_with?(fence[0]) && closer[1].size >= fence.size
      end

      # Three or more of one of - * _, spaces between allowed.
      def rule?(line)
        trimmed = line.strip
        mark = trimmed[0]
        return false unless trimmed.size >= 3 && "-*_".include?(mark.to_s)

        trimmed.delete(" ").then { _1.size >= 3 && _1.count(mark) == _1.size }
      end

      # A line holding one image and nothing else, with an address the
      # original keeps.
      def standalone_image(line, opts)
        match = STANDALONE_IMAGE.match(line)
        return unless match && line.strip == match[0]

        url = decode_destination(destination_of(match[2]))
        return unless safe_url?(url)

        { type: :image, url: normalized_url(url), alt: plain_text(inline(match[1], opts, autolinks: false)) }
      end

      def delimiter_row?(line)
        return false unless line.include?("|")

        cells = line.split("|").map(&:strip).reject(&:empty?)
        cells.any? && cells.all? { _1.match?(DELIMITER_CELL) }
      end

      # A table: the header row, the delimiter row's alignments, then every
      # following line that holds a pipe. Body rows take the header's
      # number of cells.
      def table(lines, index, opts)
        header = row_cells(lines[index])
        align = row_cells(lines[index + 1]).map do |cell|
          left = cell.start_with?(":")
          right = cell.end_with?(":")
          if left && right then :center
          elsif right then :right
          elsif left then :left
          end
        end
        rows = [ header.map { cell(_1, opts) } ]
        index += 2
        while index < lines.size && lines[index].include?("|") && !lines[index].strip.empty?
          cells = row_cells(lines[index]).first(header.size)
          cells += [ "" ] * (header.size - cells.size)
          rows << cells.map { cell(_1, opts) }
          index += 1
        end
        [ { type: :table, align: align.first(header.size), rows: rows }, index ]
      end

      def cell(text, opts) = inline(text, opts, table_cell: true)

      # A row's cells: the outer pipes and spaces dropped, split on every
      # pipe a backslash does not escape.
      def row_cells(line)
        content = line.strip.delete_prefix("|").strip
        content = content.delete_suffix("|") unless content.end_with?("\\|")
        cells = [ +"" ]
        index = 0
        while index < content.size
          if content[index] == "\\" && content[index + 1] == "|"
            cells.last << "\\|"
            index += 2
          elsif content[index] == "|"
            cells << +""
            index += 1
          else
            cells.last << content[index]
            index += 1
          end
        end
        cells.map(&:strip)
      end

      # A quote: its marked lines, and unmarked lines that continue a
      # paragraph it ends with.
      def blockquote(lines, index, opts)
        quoted = []
        open_paragraph = nil
        while index < lines.size
          line = lines[index]
          if QUOTE.match?(line)
            quoted << line.sub(QUOTE_PREFIX, "")
            open_paragraph = nil
          elsif !quoted.last.to_s.strip.empty? && lazy_line?(lines, index)
            open_paragraph = ends_in_paragraph?(quoted.join("\n"), opts) if open_paragraph.nil?
            break unless open_paragraph

            quoted << line
          else
            break
          end
          index += 1
        end
        [ { type: :blockquote, children: blocks(quoted, nested(opts)) }, index ]
      end

      # A list: items of one bullet (or one number delimiter) at one
      # indentation. An item holds its first line, the lines indented past
      # its marker, lazy lines that continue its paragraph, and, after
      # blank lines, lines indented to its content.
      def list(lines, start, ordered, opts)
        base = indent(lines[start])
        first = nil
        if ordered
          match = lines[start].match(/\A *(\d+)([.)]) /)
          first = match[1].to_i
          marker = /\A *\d+#{Regexp.escape(match[2])} /
          item_start = /\A {#{base}}\d+#{Regexp.escape(match[2])} /
        else
          marker = /\A *[-*+] /
          item_start = /\A {#{base}}#{Regexp.escape(lines[start].lstrip[0])} /
        end
        starts_item = ->(line) { item_start.match?(line) && !rule?(line) }
        items = []
        index = start
        while index < lines.size && starts_item.(lines[index])
          item, index = list_item(lines, index, base, marker, opts)
          items << item
          ahead = index
          ahead += 1 while ahead < lines.size && lines[ahead].strip.empty?
          index = ahead if ahead > index && ahead < lines.size && starts_item.(lines[ahead])
        end
        [ { type: :list, ordered: ordered, start: first, children: items }, index ]
      end

      def list_item(lines, index, base, marker, opts)
        line = lines[index]
        content = line.sub(marker, "")
        marker_end = line.size - content.size
        spaces = indent(content)
        column = spaces >= 4 ? marker_end : marker_end + spaces
        task = TASK.match(content.lstrip)
        text = task ? task[2] : content.lstrip
        index += 1
        sub = []
        lazy_lines = Set.new
        open_paragraph = nil
        while index < lines.size && !lines[index].strip.empty?
          if indent(lines[index]) > base
            sub << lines[index]
            open_paragraph = nil
          elsif lazy_line?(lines, index, in_list: true)
            open_paragraph = ends_in_paragraph?(item_source(text, sub, lazy_lines), opts) if open_paragraph.nil?
            break unless open_paragraph

            lazy_lines << sub.size
            sub << lines[index]
          else
            break
          end
          index += 1
        end
        loop do
          after = index
          after += 1 while after < lines.size && lines[after].strip.empty?
          break if after == index || after >= lines.size || indent(lines[after]) < column

          (after - index).times { sub << "" }
          index = after
          while index < lines.size && !lines[index].strip.empty? && indent(lines[index]) >= column
            sub << lines[index]
            index += 1
          end
        end
        children = blocks(item_source(text, sub, lazy_lines).split("\n", -1), nested(opts))
        [ { type: :list_item, checked: task ? task[1].downcase == "x" : nil, children: children }, index ]
      end

      # An item's own text: its first line, then its other lines with their
      # shared indentation taken off (a lazy line loses all of its own).
      def item_source(text, sub, lazy_lines)
        return text if sub.empty?

        indents = sub.each_with_index.filter_map { |line, at| indent(line) unless line.strip.empty? || lazy_lines.include?(at) }
        least = indents.min || 0
        rest = sub.each_with_index.map do |line, at|
          next "" if line.strip.empty?

          line[(lazy_lines.include?(at) ? indent(line) : least)..]
        end
        "#{text}\n#{rest.join("\n")}"
      end

      # Whether a line may continue a paragraph without its container's
      # marker or indentation: not blank, and starting no other block.
      def lazy_line?(lines, index, in_list: false)
        line = lines[index]
        return false if line.nil? || line.strip.empty?
        return false if HEADING_START.match?(line) || FENCE.match?(line) || rule?(line) || QUOTE.match?(line) ||
                        BULLET.match?(line) || (in_list ? ORDERED : ORDERED_ONE).match?(line)

        !(line.include?("|") && index + 1 < lines.size && delimiter_row?(lines[index + 1]))
      end

      def ends_in_paragraph?(source, opts)
        ends_in_paragraph_nodes?(blocks(source.split("\n", -1), nested(opts)))
      end

      def ends_in_paragraph_nodes?(nodes)
        last = nodes.last
        case last&.dig(:type)
        when :paragraph then true
        when :blockquote then ends_in_paragraph_nodes?(last[:children])
        when :list then ends_in_paragraph_nodes?(last[:children].last&.dig(:children) || [])
        else false
        end
      end

      # A paragraph runs until a blank line or a line that starts a block
      # (any line holding a pipe ends it, as a table row might).
      def paragraph(lines, index, opts)
        body = [ lines[index] ]
        index += 1
        while index < lines.size && !lines[index].strip.empty? && !block_start?(lines[index])
          body << lines[index]
          index += 1
        end
        text = body.map(&:lstrip).join("\n").rstrip
        [ { type: :paragraph, children: inline(text, opts) }, index ]
      end

      def block_start?(line)
        HEADING_START.match?(line) || FENCE.match?(line) || rule?(line) || QUOTE.match?(line) ||
          BULLET.match?(line) || ORDERED_ONE.match?(line) || line.include?("|")
      end

      def indent(line) = line[/\A */].size

      # --- inline ------------------------------------------------------------

      # A block's inline content; with autolink: :gfm, bare addresses in its
      # text become links.
      def inline(text, opts, table_cell: false, autolinks: true)
        nodes = inline_nodes(text, opts, table_cell)
        opts[:autolink] && autolinks ? autolinked(nodes) : nodes
      end

      def inline_nodes(text, opts, table_cell)
        nodes = []
        runs = []
        index = 0
        while index < text.size
          char = text[index]
          if char == "\\" && index + 1 < text.size
            if text[index + 1] == "\n"
              nodes << { type: :break }
              index += 2
              next
            elsif text[index + 1].match?(ASCII_PUNCTUATION)
              append_text(nodes, runs, text[index + 1])
              index += 2
              next
            end
          end

          if char == "`"
            opener = text.match(/`+/, index)[0]
            close = code_closer(text, index + opener.size, opener.size)
            if close
              value = text[(index + opener.size)...close]
              value = value.gsub("\\|", "|") if table_cell
              nodes << { type: :code, value: value }
              index = close + opener.size
            else
              append_text(nodes, runs, opener)
              index += opener.size
            end
            next
          end

          if char == "【" && (citation = fullwidth_citation(text, index, opts))
            nodes << { type: :citation, source_id: citation[0] }
            index = citation[1]
            next
          end

          if char == "!" && text[index + 1] == "[" && (image = image_at(text, index, opts, table_cell))
            nodes << image[0]
            index = image[1]
            next
          end

          if char == "[" && (citation = bracket_citation(text, index, opts))
            nodes << { type: :citation, source_id: citation[0] }
            index = citation[1]
            next
          end

          if char == "[" && (link = link_at(text, index, opts, table_cell))
            nodes << link[0]
            index = link[1]
            next
          end

          if char == "*" || char == "_"
            finish = index
            finish += 1 while text[finish] == char
            run = delimiter_run(char, text, index, finish)
            if run[:can_open] || run[:can_close]
              nodes << run[:node]
              runs << run
            else
              append_text(nodes, runs, text[index...finish])
            end
            index = finish
            next
          end

          if char == "~" && text[index + 1] == "~" && (close = text.index("~~", index + 2))
            nodes << { type: :delete, children: inline_nodes(text[(index + 2)...close], opts, table_cell) }
            index = close + 2
            next
          end

          if char == "&" && (reference = text[index..][REFERENCE])
            append_text(nodes, runs, decode_reference(reference))
            index += reference.size
            next
          end

          finish = index + 1
          finish += 1 while finish < text.size && !SPECIAL.include?(text[finish])
          content = text[index...finish]
          if finish < text.size && text[finish] == "\n" && (spaces = content[/ +\z/].to_s.size) >= 2
            append_text(nodes, runs, content[0...-spaces]) if content.size > spaces
            nodes << { type: :break }
            index = finish + 1
            next
          end
          append_text(nodes, runs, content)
          index = finish
        end
        runs.empty? ? nodes : emphasis(nodes, runs)
      end

      # Text joins the text before it, unless that is a delimiter run still
      # waiting to be paired.
      def append_text(nodes, runs, value)
        last = nodes.last
        if last && last[:type] == :text && runs.none? { _1[:node].equal?(last) }
          last[:value] = last[:value] + value
        else
          nodes << { type: :text, value: +value }
        end
      end

      # The start of the next backtick run exactly count long, or nil.
      def code_closer(text, from, count)
        while (run = text.match(/`+/, from))
          return run.begin(0) if run[0].size == count

          from = run.end(0)
        end
      end

      def fullwidth_citation(text, index, opts)
        return unless opts[:source_ids]

        close = text.index("】", index + 1) or return
        id = text[(index + 1)...close]
        [ id, close + 1 ] if !id.empty? && opts[:source_ids].include?(id)
      end

      def bracket_citation(text, index, opts)
        return unless opts[:source_ids]

        close = text.index("]", index + 1) or return
        return if text[close + 1] == "("

        id = text[(index + 1)...close]
        [ id, close + 1 ] if !id.empty? && opts[:source_ids].include?(id)
      end

      def image_at(text, index, opts, table_cell)
        close = bracket_close(text, index + 1) or return
        return unless text[close + 1] == "("

        paren = paren_close(text, close + 1) or return
        url = decode_destination(destination_of(text[(close + 2)...paren]))
        unless safe_url?(url)
          return [ { type: :text, value: text[index..paren] }, paren + 1 ]
        end

        alt = plain_text(break_lines(inline_nodes(text[(index + 2)...close], opts, table_cell)))
        [ { type: :image, url: normalized_url(url), alt: alt }, paren + 1 ]
      end

      def link_at(text, index, opts, table_cell)
        close = bracket_close(text, index) or return
        return unless text[close + 1] == "("

        paren = paren_close(text, close + 1) or return
        url = decode_destination(destination_of(text[(close + 2)...paren]))
        unless safe_url?(url)
          return [ { type: :text, value: text[index..paren] }, paren + 1 ]
        end

        children = inline_nodes(text[(index + 1)...close], opts, table_cell)
        [ { type: :link, url: normalized_url(url), children: children }, paren + 1 ]
      end

      # The bracket that closes the one at index: brackets nest, and an
      # escaped bracket or one inside a code span does not count.
      def bracket_close(text, index)
        depth = 0
        at = index
        while at < text.size
          case text[at]
          when "\\" then at += 1
          when "`"
            run = text.match(/`+/, at)[0]
            close = code_closer(text, at + run.size, run.size)
            at = close + run.size - 1 if close
          when "[" then depth += 1
          when "]"
            depth -= 1
            return at if depth.zero?
          end
          at += 1
        end
        nil
      end

      # The parenthesis that closes the one at index, past balanced pairs,
      # escapes and an <angle> destination.
      def paren_close(text, index)
        depth = 0
        at = index
        angle = false
        while at < text.size
          char = text[at]
          if char == "\\"
            at += 2
            next
          end
          if angle
            angle = false if char == ">"
            return nil if char == "\n"
          elsif char == "<" && text[(index + 1)...at].strip.empty?
            angle = true
          elsif char == "("
            depth += 1
          elsif char == ")"
            depth -= 1
            return at if depth.zero?
          end
          at += 1
        end
        nil
      end

      # The destination inside a link's parentheses, without its title.
      def destination_of(content)
        match = DESTINATION.match(content)
        match ? (match[1] || match[2] || content) : content
      end

      # Backslash escapes and character references decoded, so the safety
      # check reads what a browser would follow.
      def decode_destination(raw)
        raw.gsub(/\\([!-\/:-@\[-`{-~])|&(?:#[xX]\h{1,6}|#\d{1,7}|[A-Za-z][A-Za-z0-9]{1,31});/) do |found|
          found.start_with?("\\") ? Regexp.last_match(1) : decode_reference(found)
        end
      end

      # A character reference as the characters it names; an unknown name
      # stays as written.
      def decode_reference(reference)
        case reference
        when /\A&#[xX](\h+);\z/ then codepoint(Regexp.last_match(1).to_i(16))
        when /\A&#(\d+);\z/ then codepoint(Regexp.last_match(1).to_i)
        else
          decoded = Nokogiri::HTML5.fragment(reference).text
          decoded.empty? ? reference : decoded
        end
      end

      def codepoint(value)
        value.zero? || value > 0x10FFFF || (0xD800..0xDFFF).cover?(value) ? "�" : [ value ].pack("U")
      end

      def break_lines(nodes)
        nodes.map do |node|
          case node[:type]
          when :break then { type: :text, value: "\n" }
          when :strong, :emphasis, :delete, :link then node.merge(children: break_lines(node[:children]))
          else node
          end
        end
      end

      # A run of * or _: left- or right-flanking by the characters around
      # it, and so whether it can open or close.
      def delimiter_run(char, text, start, finish)
        before = start.zero? ? nil : text[start - 1]
        after = text[finish]
        space_before = before.nil? || before.match?(WHITESPACE)
        space_after = after.nil? || after.match?(WHITESPACE)
        punct_before = !before.nil? && before.match?(PUNCTUATION)
        punct_after = !after.nil? && after.match?(PUNCTUATION)
        left = !space_after && (!punct_after || space_before || punct_before)
        right = !space_before && (!punct_before || space_after || punct_after)
        length = finish - start
        {
          node: { type: :text, value: text[start...finish] }, char: char, original: length, length: length,
          can_open: char == "*" ? left : left && (!right || punct_before),
          can_close: char == "*" ? right : right && (!left || punct_after)
        }
      end

      # Pairs the runs into emphasis and strong, as CommonMark's
      # process-emphasis does: each closer takes the nearest opener the rule
      # of three allows, two characters for strong when both have two, and
      # the nodes between become its children. ***x*** keeps strong outside
      # emphasis, as the original draws it. Unpaired runs stay text.
      def emphasis(nodes, runs)
        stack = runs.dup
        closer_at = 0
        while closer_at < stack.size
          closer = stack[closer_at]
          unless closer[:can_close] && closer[:length].positive?
            closer_at += 1
            next
          end
          opener_at = (closer_at - 1).downto(0).find { |at| pairs?(stack[at], closer) }
          unless opener_at
            if closer[:can_open]
              closer_at += 1
            else
              stack.delete_at(closer_at)
            end
            next
          end
          opener = stack[opener_at]
          if depth(nodes, opener, closer) >= MAX_EMPHASIS_DEPTH
            stack.delete_at(opener_at)
            closer_at -= 1
            closer[:can_close] = false
            next
          end
          use = opener[:length] >= 2 && closer[:length] >= 2 ? 2 : 1
          wrap(nodes, opener, closer, use)
          stack.slice!((opener_at + 1)...closer_at)
          closer_at = opener_at + 1
          if opener[:length].zero?
            stack.delete_at(opener_at)
            closer_at -= 1
          end
          stack.delete_at(closer_at) if closer[:length].zero?
        end
        merge_text(nodes.reject { _1[:type] == :text && _1[:value].empty? })
      end

      def pairs?(candidate, closer)
        odd = (closer[:can_open] || candidate[:can_close]) &&
              ((candidate[:original] + closer[:original]) % 3).zero? &&
              !((candidate[:original] % 3).zero? && (closer[:original] % 3).zero?)
        candidate[:char] == closer[:char] && candidate[:can_open] && candidate[:length].positive? && !odd
      end

      # The nodes between a pair become its strong or emphasis; each run
      # gives up the characters it used.
      def wrap(nodes, opener, closer, use)
        from = nodes.index { _1.equal?(opener[:node]) }
        to = nodes.index { _1.equal?(closer[:node]) }
        children = nodes[(from + 1)...to]
        wrapper = if use == 2
          { type: :strong, children: children }
        elsif children.size == 1 && children[0][:type] == :strong && same_pair?(children[0][:pair], opener, closer)
          { type: :strong, children: [ { type: :emphasis, children: children[0][:children] } ] }
        else
          { type: :emphasis, children: children }
        end
        wrapper[:pair] = [ opener, closer ] if use == 2
        opener[:length] -= use
        closer[:length] -= use
        opener[:node][:value] = opener[:node][:value][0, opener[:length]]
        closer[:node][:value] = closer[:node][:value][0, closer[:length]]
        nodes[(from + 1)...to] = [ wrapper ]
      end

      # Whether a strong was made by this very opener and closer.
      def same_pair?(pair, opener, closer) = pair && pair[0].equal?(opener) && pair[1].equal?(closer)

      def depth(nodes, opener, closer)
        from = nodes.index { _1.equal?(opener[:node]) }
        to = nodes.index { _1.equal?(closer[:node]) }
        nested_depth(nodes[(from + 1)...to])
      end

      def nested_depth(nodes)
        nodes.map { %i[strong emphasis].include?(_1[:type]) ? 1 + nested_depth(_1[:children]) : 0 }.max || 0
      end

      # Adjacent text nodes as one, at every level, without the pairing marks.
      def merge_text(nodes)
        nodes.each_with_object([]) do |node, out|
          node = node.except(:pair)
          node = node.merge(children: merge_text(node[:children])) if node[:children]
          if node[:type] == :text && out.last&.dig(:type) == :text
            out[-1] = { type: :text, value: out.last[:value] + node[:value] }
          else
            out << node
          end
        end
      end

      # --- GFM autolinks -----------------------------------------------------

      # Bare addresses in text become links, inside emphasis too, never
      # inside a link, code, an image or a citation.
      def autolinked(nodes)
        merge_text(nodes.flat_map do |node|
          case node[:type]
          when :text then split_autolinks(node[:value])
          when :strong, :emphasis, :delete then [ node.merge(children: autolinked(node[:children])) ]
          else [ node ]
          end
        end)
      end

      def split_autolinks(text)
        out = []
        cursor = 0
        autolink_matches(text).each do |start, finish, href, display|
          out << { type: :text, value: text[cursor...start] } if start > cursor
          out << { type: :link, url: normalized_url(href), children: [ { type: :text, value: display } ] }
          cursor = finish
        end
        out << { type: :text, value: text[cursor..] } if cursor < text.size
        out
      end

      def autolink_matches(text)
        found = []
        text.scan(ANGLE_URL) { found << match_at($~, $~[1], $~[1]) if safe_url?($~[1]) }
        text.scan(ANGLE_EMAIL) { found << match_at($~, "mailto:#{$~[1]}", $~[1]) }
        text.scan(URL_LITERAL) { literal(found, text, $~, "") }
        text.scan(WWW_LITERAL) { literal(found, text, $~, "http://") unless text[[ $~.begin(0) - 3, 0 ].max, 3] == "://" }
        bare_emails(found, text)
        resolved = []
        found.sort_by(&:first).each { |match| resolved << match if resolved.empty? || match[0] >= resolved.last[1] }
        resolved
      end

      def match_at(match, href, display) = [ match.begin(0), match.end(0), href, display ]

      def literal(found, text, match, scheme)
        start = match.begin(0)
        return if start.positive? && text[start - 1].match?(URL_CONTINUATION)
        return if text[[ start - 2, 0 ].max, 2] == "]("

        cleaned = peel(match[0])
        found << [ start, start + cleaned.size, "#{scheme}#{cleaned}", cleaned ] unless cleaned.empty?
      end

      # Trailing sentence punctuation, and a ) with no ( to close, are not
      # part of a bare address.
      def peel(url)
        opens = url.count("(")
        closes = url.count(")")
        finish = url.size
        while finish.positive?
          char = url[finish - 1]
          if TRAILING_PUNCTUATION.include?(char)
            finish -= 1
          elsif char == ")" && closes > opens
            closes -= 1
            finish -= 1
          else
            break
          end
        end
        url[0, finish]
      end

      # A bare address: a local part, @, and a domain with a dot, not
      # following mailto:.
      def bare_emails(found, text)
        text.scan(BARE_EMAIL) do
          start = $~.begin(0)
          next if text[[ start - 7, 0 ].max...start] == "mailto:"

          found << match_at($~, "mailto:#{$~[0]}", $~[0])
        end
      end
    end
  end
end

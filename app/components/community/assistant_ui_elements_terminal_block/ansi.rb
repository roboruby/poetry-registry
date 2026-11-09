# frozen_string_literal: true

module Community
  module AssistantUiElementsTerminalBlock
    # The terminal block's ANSI reader: one output line in, its styled
    # segments out, every escape sequence consumed. Call it by full name,
    # Community::AssistantUiElementsTerminalBlock::Ansi.parse(line).
    #
    # It reads CSI sequences (ESC [ or the C1 introducer U+009B) and applies
    # SGR 0, 1, 2, 22, 39 and the 16 foreground colours, skipping 38/48's
    # extended colour arguments; it drops OSC strings (ESC ] or U+009D, ended
    # by BEL or ESC \), DCS, PM and APC strings (ended by ESC \), charset
    # designations (ESC ( X) and any other two-character escape. An
    # unterminated CSI drops the rest of the line. Adjacent text with one
    # style merges into one segment.
    #
    # Adapted from @assistant-ui/elements-terminal-block's parseAnsi (MIT,
    # Copyright (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # The original indexes UTF-16 units; this indexes characters, which only
    # differs for an escape followed directly by an astral character (an
    # emoji), where the original leaves half of it behind.
    module Ansi
      COLORS = [ 30, 31, 32, 33, 34, 35, 36, 37, 90, 91, 92, 93, 94, 95, 96, 97 ].freeze

      ESC = "\e"
      CSI_C1 = "\u009b"
      OSC_C1 = "\u009d"
      BEL = "\u0007"
      STRING_INTRODUCERS = [ "P", "^", "_" ].freeze
      CHARSETS = [ "(", ")", "*", "+", "-", ".", "/" ].freeze

      # A run of text and its style: color (an SGR code from COLORS, or
      # nil), bold and dim.
      Segment = Struct.new(:text, :color, :bold, :dim, keyword_init: true)

      module_function

      # @param line [String] one line of terminal output
      # @return [Array<Segment>] the line's text, split where its style changes
      def parse(line)
        chars = line.to_s.scrub.chars
        state = { color: nil, bold: false, dim: false }
        segments = []
        index = 0

        append = lambda do |text|
          next if text.empty?

          previous = segments.last
          if previous && previous.color == state[:color] && previous.bold == state[:bold] && previous.dim == state[:dim]
            previous.text += text
          else
            segments << Segment.new(text: +text, **state)
          end
        end

        while index < chars.length
          nxt = (index...chars.length).find { |i| chars[i] == ESC || chars[i] == CSI_C1 || chars[i] == OSC_C1 }

          if nxt.nil?
            append.call(chars[index..].join)
            break
          end

          append.call(chars[index...nxt].join)
          escape = chars[nxt] == ESC
          csi = chars[nxt] == CSI_C1 || chars[nxt + 1] == "["
          osc = chars[nxt] == OSC_C1 || chars[nxt + 1] == "]"

          if csi
            start = nxt + (escape ? 2 : 1)
            finish = csi_end(chars, start)
            break if finish == chars.length

            apply_sgr(chars[start...finish].join, state) if chars[finish] == "m"
            index = finish + 1
          elsif osc
            index = string_end(chars, nxt + (escape ? 2 : 1), bell: true)
          elsif escape && STRING_INTRODUCERS.include?(chars[nxt + 1])
            index = string_end(chars, nxt + 2, bell: false)
          else
            index = escape && CHARSETS.include?(chars[nxt + 1]) ? nxt + 3 : nxt + 2
          end
        end

        segments
      end

      # The line's text with every escape removed.
      def plain_text(line) = parse(line).map(&:text).join

      # A run time as the original shows it: 840ms, 3.2s, 12s, 1m 12s.
      def format_duration(duration_ms)
        duration = Community::AssistantUiElementsRangeHelper.clamp(duration_ms, 0, 9_007_199_254_740_991).floor
        return "#{duration}ms" if duration < 1000

        if duration < 60_000
          # Math.round(duration / 100) / 10: half up, as JavaScript rounds.
          tenths = (duration / 100.0 + 0.5).floor
          return tenths % 10 == 0 ? "#{tenths / 10}s" : format("%.1fs", tenths / 10.0)
        end

        minutes = duration / 60_000
        seconds = (duration % 60_000) / 1000
        "#{minutes}m #{seconds.to_s.rjust(2, "0")}s"
      end

      def csi_end(chars, start)
        (start...chars.length).find { |i| chars[i].ord.between?(0x40, 0x7e) } || chars.length
      end

      def string_end(chars, start, bell:)
        (start...chars.length).each do |i|
          return i + 1 if bell && chars[i] == BEL
          return i + 2 if chars[i] == ESC && chars[i + 1] == "\\"
        end
        chars.length
      end

      def apply_sgr(value, state)
        # JavaScript's "".split(";") is [""], Ruby's is []; keep the trailing empties too.
        parts = value.split(";", -1)
        parts = [ "" ] if parts.empty?
        index = 0
        while index < parts.length
          code = parts[index] == "" ? 0 : js_number(parts[index])
          if code == 38 || code == 48
            index += { "2" => 4, "5" => 2 }.fetch(parts[index + 1], 1)
          elsif code == 0
            state[:color] = nil
            state[:bold] = false
            state[:dim] = false
          elsif code == 1
            state[:bold] = true
          elsif code == 2
            state[:dim] = true
          elsif code == 22
            state[:bold] = false
            state[:dim] = false
          elsif code == 39
            state[:color] = nil
          elsif COLORS.include?(code)
            state[:color] = code.to_i
          end
          index += 1
        end
      end

      # JavaScript's Number(string) for an SGR parameter: decimal (with
      # exponent), 0x/0o/0b integers, surrounding whitespace ignored, blank
      # is 0, anything else NaN (which matches no code).
      def js_number(text)
        text = text.strip
        return 0 if text.empty?
        return text.to_f if text.match?(/\A[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?\z/)
        return Integer(text) if text.match?(/\A0([xX]\h+|[oO][0-7]+|[bB][01]+)\z/)

        Float::NAN
      end
      private_class_method :csi_end, :string_end, :apply_sgr, :js_number
    end
  end
end

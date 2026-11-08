# frozen_string_literal: true

require "bigdecimal"

module Community
  module AssistantUiNumberRoll
    # A number that rolls its digits like an odometer when its value
    # changes. The server renders the finished number: the formatted text
    # for screen readers, and beside it, hidden from them, one part per
    # character, each digit a strip of ten cells positioned by the
    # registered `--aui-number-roll-pos` property. When the value changes
    # (a Turbo morph, a stream, or a host writing the value attribute) the
    # controller rolls each digit by the shortest way, or the way trend:
    # names, and slides characters that enter or leave. Browsers without
    # CSS mod() show the plain text, and reduced motion swaps the number.
    #
    # The server formats the way Intl.NumberFormat does for English
    # locales, from the same camelCase options: style (decimal, currency,
    # percent), currency, minimumFractionDigits, maximumFractionDigits,
    # minimumIntegerDigits, useGrouping and notation (standard, compact).
    #
    # Adapted from assistant-ui's number-roll (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example A live count
    #   <%= assistant_ui_number_roll(value: @stars, format: { notation: "compact" }) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_number_roll

      TRENDS = %i[auto up down].freeze
      CURRENCY_SYMBOLS = { "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥", "CAD" => "CA$", "AUD" => "A$",
                           "INR" => "₹", "CNY" => "CN¥", "KRW" => "₩", "MXN" => "MX$" }.freeze
      WHOLE_CURRENCIES = %w[JPY KRW].freeze
      COMPACT_UNITS = [ [ 0, nil ], [ 3, "K" ], [ 6, "M" ], [ 9, "B" ], [ 12, "T" ] ].freeze

      AGENT_RULES = [
        "value: is the real number; the server renders it formatted, and a change rolls to the new one.",
        "format: takes Intl.NumberFormat options with camelCase keys; pass locale: so server and browser agree."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-number-roll" do
            register
            value :value, from: :value_number
            value :format, from: :format_json, if: -> { format_options.any? }
            value :locale, from: :locale_string, if: -> { locale.present? }
            value :prefix, if: -> { prefix.present? }
            value :suffix, if: -> { suffix.present? }
            value :trend, from: :trend_string, unless: -> { trend == :auto }
            value :duration
            action :command, on: :command
          end
        end
        on(:text) { controller(:"community--assistant-ui-number-roll") { target :text } }
        on(:plain) { controller(:"community--assistant-ui-number-roll") { target :plain } }
        on(:rolls) { controller(:"community--assistant-ui-number-roll") { target :rolls } }
      end

      option :value, :float, required: true, doc: "The number shown."
      option :format, ActiveModel::Type::Value.new, default: {},
                      doc: "Intl.NumberFormat options, camelCase keys (style, currency, minimumFractionDigits, " \
                           "maximumFractionDigits, minimumIntegerDigits, useGrouping, notation)."
      option :locale, :string, doc: "The Intl locale the browser formats with; the server writes English."
      option :prefix, :string, doc: "Text before the number."
      option :suffix, :string, doc: "Text after the number."
      option :trend, :symbol, default: :auto, doc: "Which way digits roll: auto (by the change's sign), up or down."
      option :duration, :integer, default: 500, doc: "The roll's length in milliseconds; entering and leaving characters take 60% of it."

      # Rails reads `format` off what it renders as the template's format; the option is read through attribute("format").
      define_method(:format) { nil }

      validates :trend, inclusion: { in: TRENDS }

      part "assistant-ui-number-roll", "The number"
      part "assistant-ui-number-roll-text", "The formatted number for screen readers"
      part "assistant-ui-number-roll-plain", "The formatted number shown where CSS mod() is missing"
      part "assistant-ui-number-roll-rolls", "The aria-hidden parts, keyed so a change keeps each place"
      part "assistant-ui-number-roll-part", "One character, sliding in or out (data-entered, data-exiting)"
      part "assistant-ui-number-roll-digit", "A digit: ten cells positioned by --aui-number-roll-pos"
      part "assistant-ui-number-roll-symbol", "A sign, separator, currency or compact suffix"

      def call
        tag.span(**root_attributes("style" => "--aui-number-roll-duration: #{duration.to_i}ms")) do
          safe_join([ tag.span(formatted, **element_attributes(:text)),
                     tag.span(formatted, "aria-hidden" => "true", **element_attributes(:plain)),
                     tag.span(safe_join(parts.map { render_part(_1) }), "aria-hidden" => "true", **element_attributes(:rolls)) ])
        end
      end

      # The number as Intl.NumberFormat writes it in English, with the prefix and suffix.
      #
      # @return [String]
      def formatted = [ prefix, atoms.map(&:last).join, suffix ].join

      # The characters keyed as the original keys them: integer digits and
      # group separators right to left (the ones digit is always int:0),
      # everything else left to right.
      #
      # @return [Array<Hash>] { key:, digit: } or { key:, symbol: }
      def parts
        list = []
        list << [ :prefix, prefix ] if prefix.present?
        atoms.each do |type, text|
          if %i[integer fraction].include?(type) then text.each_char { list << [ type, _1 ] }
          else list << [ type, text ]
          end
        end
        list << [ :suffix, suffix ] if suffix.present?
        counts = Hash.new(0)
        key = ->(type) { "#{type}:#{(counts[type] += 1) - 1}" }
        keyed = Array.new(list.size)
        list.each_index.reverse_each do |i|
          type, text = list[i]
          keyed[i] = { key: key.("int"), digit: text.to_i } if type == :integer
          keyed[i] = { key: key.("group"), symbol: text } if type == :group
        end
        list.each_with_index do |(type, text), i|
          keyed[i] = { key: key.("fraction"), digit: text.to_i } if type == :fraction
          keyed[i] ||= { key: "#{key.(type)}:#{text}", symbol: text }
        end
        keyed
      end

      private

      def render_part(part)
        inner = if part.key?(:digit)
                  cells = (0..9).map { tag.span("", "data-slot" => "assistant-ui-number-roll-cell", "data-d" => _1, "style" => "--aui-number-roll-cell: #{_1}") }
                  tag.span(safe_join([ tag.span("", "data-slot" => "assistant-ui-number-roll-sizer", "data-d" => part[:digit]), *cells ]),
                           **element_attributes(:digit, { "data-digit" => part[:digit], "style" => "--aui-number-roll-pos: #{part[:digit]}" }))
        else
                  tag.span(part[:symbol], **element_attributes(:symbol))
        end
        tag.span(tag.span(inner, "data-slot" => "assistant-ui-number-roll-clip"), **element_attributes(:part, { "data-key" => part[:key] }))
      end

      # Intl.NumberFormat#formatToParts for English: [type, text] pairs.
      def atoms
        @atoms ||= begin
          opts = format_options
          style = opts["style"] || "decimal"
          number = BigDecimal(value.to_f.to_s)
          number *= 100 if style == "percent"
          negative = number.negative?
          digits, unit = rounded(number.abs, opts, style)
          int, frac = digits.split(".")
          int = int.rjust(opts["minimumIntegerDigits"].to_i, "0")
          number_atoms = grouped(int, opts).map { _1 == "," ? [ :group, "," ] : [ :integer, _1 ] }
          number_atoms += [ [ :decimal, "." ], [ :fraction, frac ] ] if frac
          number_atoms << [ :compact, unit ] if unit
          sign = negative ? [ [ :sign, "-" ] ] : []
          case style
          when "currency"
            code = opts["currency"].to_s.upcase
            symbol = CURRENCY_SYMBOLS[code]
            sign + (symbol ? [ [ :currency, symbol ] ] : [ [ :currency, code ], [ :literal, " " ] ]) + number_atoms
          when "percent" then sign + number_atoms + [ [ :percentSign, "%" ] ]
          else sign + number_atoms
          end
        end
      end

      # The rounded absolute number as a plain decimal string, and its compact unit.
      def rounded(number, opts, style)
        return [ plain(number, *fraction_digits(opts, style)), nil ] unless opts["notation"] == "compact"

        explicit = opts.key?("maximumFractionDigits") || opts.key?("minimumFractionDigits")
        index = COMPACT_UNITS.rindex { |exp, _| number >= BigDecimal(10)**exp } || 0
        loop do
          exp, unit = COMPACT_UNITS[index]
          scaled = number / (BigDecimal(10)**exp)
          min, max = explicit ? fraction_digits(opts, "compact") : [ 0, [ 2 - scaled.exponent, 0 ].max ]
          text = plain(scaled, min, max)
          return [ text, unit ] unless BigDecimal(text) >= 1000 && index < COMPACT_UNITS.size - 1

          index += 1
        end
      end

      def fraction_digits(opts, style)
        currency_digits = WHOLE_CURRENCIES.include?(opts["currency"].to_s.upcase) ? 0 : 2
        default_min, default_max = { "currency" => [ currency_digits, currency_digits ], "percent" => [ 0, 0 ], "compact" => [ 0, 0 ] }
                                   .fetch(style, [ 0, 3 ])
        max = opts["maximumFractionDigits"]&.to_i
        min = opts["minimumFractionDigits"]&.to_i || [ default_min, max || default_min ].min
        [ min, [ max || [ default_max, min ].max, min ].max ]
      end

      # Rounds half away from zero to max fraction digits, keeping at least min.
      def plain(number, min, max)
        int, frac = number.round(max, :half_up).to_s("F").split(".")
        frac = frac.to_s.ljust(max, "0")[0, max].sub(/0+\z/, "")
        frac = frac.ljust(min, "0")
        frac.empty? ? int : "#{int}.#{frac}"
      end

      # Integer digits with commas: always in standard notation, from five digits in compact (Intl's min2).
      def grouped(int, opts)
        grouping = opts.fetch("useGrouping", true)
        return [ int ] if grouping == false || grouping == "false" || (opts["notation"] == "compact" && int.size < 5)

        int.reverse.scan(/\d{1,3}/).map(&:reverse).reverse.flat_map { [ _1, "," ] }[0...-1]
      end

      def format_options = (attribute("format") || {}).to_h.transform_keys(&:to_s)
      def value_number = value.to_f
      def format_json = format_options.to_json
      def locale_string = locale.to_s
      def trend_string = trend.to_s
    end
  end
end

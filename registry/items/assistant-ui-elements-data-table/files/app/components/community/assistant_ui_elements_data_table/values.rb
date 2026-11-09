# frozen_string_literal: true

require "bigdecimal"
require "time"

module Community
  module AssistantUiElementsDataTable
    # The original's Value, compareValues and Intl formatting, on the server:
    # numbers, currency, percents, deltas and dates print the way en-US Intl
    # prints them in the browser (1.3M, $18.42, 91.4%, Nov 8, 2026,
    # 2 hours ago), and rows compare the way the original sorts them.
    #
    # Adapted from assistant-ui's elements-data-table (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    module Values
      RANGE = Community::AssistantUiElementsRangeHelper

      ISO_DATE = /\A\d{4}-\d{2}-\d{2}(?:T.*)?\z/
      DATE_ONLY = /\A\d{4}-\d{2}-\d{2}\z/
      MONTHS = %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec].freeze
      COMPACT = [ [ 1e12, "T" ], [ 1e9, "B" ], [ 1e6, "M" ], [ 1e3, "K" ] ].freeze
      SYMBOLS = { "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥", "INR" => "₹", "CNY" => "CN¥",
                  "CAD" => "CA$", "AUD" => "A$", "KRW" => "₩", "BRL" => "R$", "MXN" => "MX$", "HKD" => "HK$",
                  "NZD" => "NZ$", "ILS" => "₪", "VND" => "₫", "TWD" => "NT$", "PHP" => "₱" }.freeze
      ZERO_DECIMAL = %w[JPY KRW VND CLP ISK UGX XAF XOF PYG RWF KMF GNF DJF VUV XPF].freeze
      RELATIVE_UNITS = [ [ "year", 31_536_000 ], [ "month", 2_592_000 ], [ "week", 604_800 ], [ "day", 86_400 ],
                         [ "hour", 3_600 ], [ "minute", 60 ], [ "second", 1 ] ].freeze
      RELATIVE_WORDS = { "year" => %w[last\ year this\ year next\ year], "month" => %w[last\ month this\ month next\ month],
                         "week" => %w[last\ week this\ week next\ week], "day" => %w[yesterday today tomorrow],
                         "hour" => [ nil, "this hour", nil ], "minute" => [ nil, "this minute", nil ],
                         "second" => [ nil, "now", nil ] }.freeze
      NUMERIC = %w[number currency percent delta].freeze

      # Intl rejected the input (a currency code that is not one): the
      # original prints the raw value instead.
      class Unformattable < StandardError; end

      module_function

      def empty?(value) = value.nil?

      def number?(value) = value.is_a?(Numeric) && !(value.is_a?(Float) && value.nan?)

      def boolean?(value) = value == true || value == false

      # String(value) the way JavaScript prints it: 18.0 is "18", arrays join.
      def text(value)
        return value.map { |item| text(item) }.join(", ") if value.is_a?(Array)
        return value.to_i.to_s if value.is_a?(Float) && value.finite? && value == value.to_i
        value.to_s
      end

      def numeric_format?(format) = NUMERIC.include?(format[:kind])

      # A Time for an epoch-ms number or an ISO date string on a real
      # calendar day, else nil. A date-time without an offset reads as UTC
      # (the server's zone; the browser read it in the viewer's).
      def as_date(value)
        if number?(value)
          Time.at(value.to_r / 1000).utc
        elsif value.is_a?(String) && value.match?(ISO_DATE) && calendar_date?(value)
          stamp = value.match?(DATE_ONLY) || value.match?(/(Z|[+-]\d{2}:?\d{2})\z/i) ? value : "#{value}Z"
          Time.iso8601(stamp.match?(DATE_ONLY) ? "#{stamp}T00:00:00Z" : stamp).utc
        end
      rescue ArgumentError
        nil
      end

      def calendar_date?(value)
        year, month, day = value[0, 10].split("-").map(&:to_i)
        return false if month < 1 || month > 12 || day < 1

        days = if month == 2 then (year % 4).zero? && (year % 100 != 0 || (year % 400).zero?) ? 29 : 28
        elsif [ 4, 6, 9, 11 ].include?(month) then 30
        else 31
        end
        day <= days
      end

      def iso(time) = time.utc.strftime("%Y-%m-%dT%H:%M:%S.%LZ")

      def with_unit(text, unit)
        return text if unit.nil? || unit.to_s.empty?

        unit.to_s.match?(/\A[%‰°]/) ? "#{text}#{unit}" : "#{text} #{unit}"
      end

      # [min, max] fraction digits for a `decimals:` option, or nil to keep
      # the format's own default.
      def fraction_digits(decimals)
        return nil unless number?(decimals) && decimals.to_f.finite?

        digits = RANGE.clamp(decimals, 0, 20).floor
        [ digits, digits ]
      end

      # Rounds half away from zero (Intl's halfExpand) to max digits, then
      # drops trailing zeros down to min, and groups the integer part.
      def decimal(number, min, max, group: true)
        rounded = BigDecimal(number.to_s).abs.round(max, :half_up)
        whole, frac = rounded.to_s("F").split(".")
        frac = (frac.to_s + "0" * max)[0, max].sub(/0+\z/, "")
        frac += "0" * (min - frac.length) if frac.length < min
        whole = whole.reverse.scan(/\d{1,3}/).join(",").reverse if group
        frac.empty? ? whole : "#{whole}.#{frac}"
      end

      def sign(number, text) = number.negative? && text.match?(/[1-9]/) ? "-#{text}" : text

      # Intl.NumberFormat's standard or compact notation, unsigned. Compact
      # with no decimals rounds to a whole number from two integer digits up
      # and to two significant digits below, as Intl does.
      def plain(number, digits, compact, default_max: 3)
        return decimal(number, *(digits || [ 0, default_max ])) unless compact

        abs = number.abs.to_f
        index = COMPACT.index { |size, _| abs >= size }
        loop do
          scaled = index ? abs / COMPACT[index][0] : abs
          body = digits ? decimal(scaled, *digits) : compact_body(scaled)
          if index && index.positive? && body.delete(",").to_f >= 1000
            index -= 1
            next
          elsif index.nil? && body.delete(",").to_f >= 1000
            index = COMPACT.length - 1
            next
          end
          return "#{body}#{index ? COMPACT[index][1] : ""}"
        end
      end

      def compact_body(scaled)
        return decimal(scaled, 0, 0) if scaled >= 10
        return "0" if scaled.zero?

        places = 1 - Math.log10(scaled).floor
        decimal(scaled, 0, [ places, 0 ].max, group: false)
      end

      def number_text(number, format)
        sign(number, plain(number, fraction_digits(format[:decimals]), format[:compact] == true))
      end

      def currency_text(number, format)
        code = format[:currency].to_s
        raise Unformattable unless code.match?(/\A[A-Za-z]{3}\z/)

        code = code.upcase
        own = ZERO_DECIMAL.include?(code) ? 0 : 2
        digits = fraction_digits(format[:decimals]) || (format[:compact] == true ? nil : [ own, own ])
        body = plain(number, digits, format[:compact] == true)
        symbol = SYMBOLS.fetch(code) { "#{code} " }
        sign(number, "#{symbol}#{body}")
      end

      def percent_text(number, format)
        share = format[:basis].to_s == "unit" ? number / 100.0 : number
        sign(share, "#{decimal(share * 100, *(fraction_digits(format[:decimals]) || [ 0, 0 ]))}%")
      end

      def delta_text(number, format)
        plain(number, fraction_digits(format[:decimals]), false)
      end

      # Intl.RelativeTimeFormat(en-US, numeric: "auto").
      def relative(time, relative_to_ms)
        seconds = (((time.to_r * 1000 - relative_to_ms) / 1000) + Rational(1, 2)).floor
        unit, size = RELATIVE_UNITS.find { |_, length| seconds.abs >= length } || [ "second", 1 ]
        amount = (seconds.to_r / size + Rational(1, 2)).floor
        words = RELATIVE_WORDS.fetch(unit)
        word = words[amount + 1] if amount.between?(-1, 1)
        return word if word

        count = decimal(amount.abs, 0, 0)
        label = amount.abs == 1 ? unit : "#{unit}s"
        amount.negative? ? "#{count} #{label} ago" : "in #{count} #{label}"
      end

      def date_text(time) = "#{MONTHS[time.month - 1]} #{time.day}, #{time.year}"

      def datetime_text(time)
        hour = time.hour % 12
        "#{date_text(time)}, #{hour.zero? ? 12 : hour}:#{format("%02d", time.min)} #{time.hour < 12 ? "AM" : "PM"}"
      end

      # The date's text: relative against relative_to_ms, or a medium date
      # (with the time for datetime), in UTC.
      def date_label(time, style, relative_to_ms)
        case style
        when "relative" then relative(time, relative_to_ms)
        when "datetime" then datetime_text(time)
        else date_text(time)
        end
      end

      # Natural, case- and accent-blind comparison (Intl.Collator with
      # numeric: true, sensitivity: "base").
      def collate(first, second) = collation_key(first) <=> collation_key(second)

      def collation_key(string)
        folded = string.unicode_normalize(:nfkd).gsub(/\p{Mn}/, "").downcase
        folded.scan(/\d+|\D+/).map { |chunk| chunk.match?(/\A\d/) ? [ 0, chunk.to_i, "" ] : [ 1, 0, chunk ] }
      end

      # The original's compareValues: empties last, dates by time, numbers,
      # booleans and lists by size, then text through the collator.
      def compare(first, second, format)
        return empty?(second) ? 0 : 1 if empty?(first)
        return -1 if empty?(second)

        if format[:kind] == "date"
          a = as_date(first)
          b = as_date(second)
          return a <=> b if a && b
        end
        return first <=> second if number?(first) && number?(second)
        return (first ? 1 : 0) <=> (second ? 1 : 0) if boolean?(first) && boolean?(second)
        return first.length <=> second.length if first.is_a?(Array) && second.is_a?(Array)

        collate(text(first), text(second)).to_i
      end
    end
  end
end

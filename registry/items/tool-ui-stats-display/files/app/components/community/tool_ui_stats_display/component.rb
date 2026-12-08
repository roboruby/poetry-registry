# frozen_string_literal: true

module Community
  module ToolUiStatsDisplay
    # A card of key figures. Each stat shows an uppercase label, a light
    # formatted value (number, compact number, currency, percent or text), an
    # optional change badge and an optional sparkline behind it. One stat is
    # shown large; several fill an auto-fit grid that gains dividers once the
    # card is 440px wide.
    #
    # Adapted from tool-ui's stats-display (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Two stats
    #   <%= tool_ui_stats_display(id: "s1", stats: [{ key: "rev", label: "Revenue", value: 12400, format: { kind: "currency", currency: "USD", decimals: 0 } }]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_stats_display

      AGENT_RULES = [
        "stats: is a list of { key:, label:, value: } hashes with optional format:, diff: and sparkline: hashes.",
        "format kinds are text, number (decimals:, compact:), currency (currency:, decimals:) and percent (decimals:, basis: fraction or unit)."
      ].freeze

      SYMBOLS = { "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥", "CAD" => "CA$", "AUD" => "A$", "INR" => "₹", "CNY" => "CN¥", "KRW" => "₩" }.freeze
      COMPACT = [ [ 1e12, "T" ], [ 1e9, "B" ], [ 1e6, "M" ], [ 1e3, "K" ] ].freeze

      option :id, :string, required: true, doc: "A stable id for the card."
      option :title, :string, doc: "Heading above the stats."
      option :description, :string, doc: "Muted line under the heading."
      option :stats, ActiveModel::Type::Value.new, default: [], doc: "Stats as { key:, label:, value: } hashes with optional format:, diff:, sparkline:."
      option :locale, :string, doc: "The locale numbers and currencies are formatted for (\"de\", \"en-GB\"); the request's when blank, or when the host has no such locale."

      part "tool-ui-stats-display", "The article holding the card"
      part "tool-ui-stats-display-card", "The bordered card"

      private

      def items = Array(stats).map { |s| s.to_h.with_indifferent_access }
      def single? = items.size == 1
      def header? = title.present? || description.present?
      def article_width = single? ? "max-w-sm" : "max-w-xl"

      def cell_classes(index) = class_names(css(:cell), ("border-t" if index.positive?))
      def stat_classes = class_names(css(:stat), single? ? "justify-center" : "justify-end")
      def value_size = single? ? "text-5xl" : "text-3xl"
      def delay(index, extra) = "animation-delay: #{index * 175 + extra}ms"

      # The locale the numbers are written for: the one asked for, or its
      # language, when the host has it; the request's otherwise. The
      # original takes the browser's language.
      def number_locale
        @number_locale ||= [ locale.to_s, locale.to_s.split("-").first ].compact_blank
                           .find { |code| I18n.available_locales.map(&:to_s).include?(code) } || I18n.locale
      end

      # Digits rounded and grouped by the locale's number format (its
      # precision format leaves the grouping out, so it is asked for).
      def grouped(number, decimals)
        delimiter = I18n.t("number.format.delimiter", locale: number_locale, default: ",")
        helpers.number_with_precision(number, precision: decimals, delimiter: delimiter, locale: number_locale)
      end

      def compact_suffix(suffix)
        t("community.tool_ui_stats_display.compact.#{suffix.downcase}", locale: number_locale, default: suffix)
      end

      # A currency by the locale's currency format, its symbol for the
      # common ones and its code for the rest.
      def currency(value, code, decimals)
        symbol = SYMBOLS[code]
        options = { precision: decimals, unit: symbol || code, locale: number_locale }
        unless symbol
          options[:format] = I18n.t("number.currency.format.format", locale: number_locale, default: "%u%n").sub("%u%n", "%u %n")
          options[:negative_format] = "-#{options[:format]}"
        end
        helpers.number_to_currency(value, **options)
      end

      # Returns [text, suffix, spoken label]
      def formatted(stat)
        value = stat[:value]
        format = (stat[:format] || {}).to_h.with_indifferent_access
        return [ value.to_s, nil, nil ] if value.is_a?(String) || format.blank?

        case format[:kind]
        when "number"
          decimals = (format[:decimals] || 0).to_i
          if format[:compact]
            limit, suffix = COMPACT.find { |floor, _| value.abs >= floor }
            return [ grouped(value / limit, decimals), compact_suffix(suffix), grouped(value, 0) ] if limit
          end
          [ grouped(value, decimals), nil, nil ]
        when "currency"
          decimals = (format[:decimals] || 2).to_i
          code = format[:currency].to_s
          sign = value.negative? ? "-" : ""
          [ currency(value, code, decimals), nil, "#{sign}#{grouped(value.abs, decimals)} #{code}" ]
        when "percent"
          decimals = (format[:decimals] || 2).to_i
          numeric = (format[:basis] || "fraction") == "fraction" ? value * 100 : value
          text = format("%.#{decimals}f", numeric)
          [ text, "%", "#{text} percent" ]
        else
          [ value.to_s, nil, nil ]
        end
      end

      def delta(diff)
        diff = diff.to_h.with_indifferent_access
        value = diff[:value].to_f
        up = diff.key?(:up_is_positive) ? diff[:up_is_positive] : (diff.key?(:upIsPositive) ? diff[:upIsPositive] : true)
        good = up ? value.positive? : value.negative?
        bad = up ? value.negative? : value.positive?
        tone =
          if good then "bg-success/10 text-success"
          elsif bad then "bg-destructive/10 text-destructive"
          else "bg-muted text-muted-foreground"
          end
        text = "#{value.negative? ? "−" : "+"}#{format("%.#{(diff[:decimals] || 1).to_i}f", value.abs)}%"
        { tone: tone, text: text, arrow: (up ? nil : (good ? "↓" : "↑")), label: diff[:label].presence }
      end

      def spark(stat)
        data = stat.dig(:sparkline, :data)
        return unless data.is_a?(Array) && data.size >= 2

        width = 64.0
        height = 24.0
        min, max = data.minmax
        range = (max - min).zero? ? 1.0 : (max - min).to_f
        points = data.each_with_index.map do |v, i|
          [ (i / (data.size - 1.0) * width).round(3), (height - (v - min) / range * height).round(3) ]
        end
        line = points.map { |x, y| "#{x},#{y}" }.join(" ")
        { line: line, area: "0,#{height.to_i} #{line} #{width.to_i},#{height.to_i}", color: stat.dig(:sparkline, :color).presence || "var(--muted-foreground)" }
      end

      # One id for the instance, asked for once (poetry_instance_id answers
      # a new one each time), so a sparkline's fill and its gradient agree.
      def gradient_id(index) = "#{@gradient_id ||= poetry_instance_id("tool-ui-stats-display")}-fill-#{index}"
    end
  end
end

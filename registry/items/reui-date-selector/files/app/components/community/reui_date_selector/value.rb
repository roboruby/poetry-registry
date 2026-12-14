# frozen_string_literal: true

require "date"

module Community
  module ReuiDateSelector
    # The date selector's value as a plain hash, and its text. A value is
    # { period:, operator:, start_date:, end_date:, year:, month:, quarter:,
    # half_year:, range_start: { year:, value: }, range_end: { year:, value: } },
    # each key optional but the first two: period is "day", "month",
    # "quarter", "half-year" or "year"; operator "is", "before", "after" or
    # "between"; the dates are Dates or ISO text; month (0 to 11), quarter
    # (0 to 3) and half_year (0 or 1) count from zero as the original's do;
    # a range end's value is the month, quarter or half-year index (0 for
    # years). Keys may be symbols or strings, snake_case or the original's
    # camelCase (startDate).
    module Value
      PERIODS = %w[day month quarter half-year year].freeze
      OPERATORS = %w[is before after between].freeze
      # The order the keys are written in, the original's.
      KEYS = %w[period operator start_date end_date year month quarter half_year range_start range_end].freeze
      CAMEL = { "startDate" => "start_date", "endDate" => "end_date", "halfYear" => "half_year",
                "rangeStart" => "range_start", "rangeEnd" => "range_end" }.freeze

      module_function

      # The value with string keys in the original's order, dates as ISO
      # text and the absent keys left out.
      def normalize(value, period: "day", operator: "is")
        given = (value || {}).to_h.transform_keys { |key| CAMEL.fetch(key.to_s, key.to_s) }
        out = { "period" => period_name(given["period"]) || period_name(period) || "day",
                "operator" => operator_name(given["operator"]) || operator_name(operator) || "is" }
        %w[start_date end_date].each do |key|
          date = to_date(given[key])
          out[key] = date.iso8601 if date
        end
        %w[year month quarter half_year].each do |key|
          out[key] = Integer(given[key]) unless given[key].nil? || given[key].to_s.empty?
        end
        %w[range_start range_end].each do |key|
          pair = given[key]
          next if pair.nil?

          pair = pair.to_h.transform_keys(&:to_s)
          out[key] = { "year" => Integer(pair["year"]), "value" => Integer(pair["value"] || 0) }
        end
        out
      end

      # The original's formatDateValue: "05/10/2025", "05/10/2025 - 05/20/2025",
      # "Jan 2026", "Q2 2025 - Q1 2026", "H1 2026", "2025 - 2027", or "" when
      # nothing is chosen. labels: are the short month, quarter and half-year
      # names; day_format: is a strftime format (%d, %-d, %m, %-m, %Y).
      def text(value, labels:, day_format: "%m/%d/%Y")
        data = normalize(value)
        case data["period"]
        when "day" then format_days(data, day_format)
        when "year" then format_years(data)
        else format_periods(data, labels)
        end
      end

      def format_days(data, day_format)
        start = to_date(data["start_date"])
        return "" unless start

        finish = to_date(data["end_date"])
        finish ? "#{format_day(start, day_format)} - #{format_day(finish, day_format)}" : format_day(start, day_format)
      end

      def format_years(data)
        if data["range_start"] && data["range_end"]
          "#{data["range_start"]["year"]} - #{data["range_end"]["year"]}"
        else
          data["year"].to_s
        end
      end

      # Months, quarters and half-years: the item's short name and the year.
      def format_periods(data, labels)
        names = labels.fetch(%w[month quarter half-year].zip(%w[months_short quarters half_years]).to_h[data["period"]])
        index = data[data["period"].tr("-", "_")]
        if data["range_start"] && data["range_end"]
          "#{names[data["range_start"]["value"]]} #{data["range_start"]["year"]} - " \
            "#{names[data["range_end"]["value"]]} #{data["range_end"]["year"]}"
        elsif data["year"] && index
          "#{names[index]} #{data["year"]}"
        else
          ""
        end
      end

      # A day in a strftime format, reading only the directives the
      # browser's parser reads too.
      def format_day(date, day_format)
        values = { "%d" => date.day.to_s.rjust(2, "0"), "%-d" => date.day.to_s, "%m" => date.month.to_s.rjust(2, "0"),
                   "%-m" => date.month.to_s, "%Y" => date.year.to_s, "%%" => "%" }
        day_format.gsub(/%-?[dmY%]/) { |directive| values.fetch(directive, directive) }
      end

      def to_date(value)
        return nil if value.nil? || value.to_s.empty?
        return value.to_date if value.respond_to?(:to_date) && !value.is_a?(String)

        Date.iso8601(value.to_s[0, 10])
      rescue Date::Error
        nil
      end

      def period_name(name)
        text = name.to_s.tr("_", "-")
        PERIODS.include?(text) ? text : nil
      end

      def operator_name(name)
        text = name.to_s
        OPERATORS.include?(text) ? text : nil
      end
    end
  end
end

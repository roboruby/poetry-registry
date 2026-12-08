# frozen_string_literal: true

module Community
  module AssistantUiElementsDataTable
    # A table of rows a model or tool returns: typed columns (numbers,
    # currency, percents, deltas, dates, booleans, links, badges, lists)
    # formatted on the server, sortable headers, and below the container's
    # md width a card list with the primary column on top. The server
    # renders the rows in sort: order; a Stimulus controller cycles a header
    # through ascending, descending and cleared in the browser from per-row
    # ranks the server writes, and dispatches
    # community--assistant-ui-elements-data-table:sort with {key, direction}
    # (or null when cleared). The server writes dates in UTC as of the
    # render; the controller writes them again in the viewer's time zone and
    # locale, as the original formats them, and keeps relative dates current
    # on the original's timer unless relative_to: fixes the time they count
    # from.
    #
    # Adapted from assistant-ui's elements-data-table (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_data_table(
    #         columns: [{ key: :model, label: "Model" }, { key: :cost, label: "Cost", format: { kind: "currency", currency: "USD" } }],
    #         rows: [{ model: "opus-5.5", cost: 18.42 }], sort: { key: :cost, direction: "desc" }) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_data_table

      CONTROLLER = :"community--assistant-ui-elements-data-table"
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      HREF = Community::AssistantUiElementsHrefHelper
      KINDS = %w[text number currency percent delta date boolean link badge list].freeze
      TONES = %w[neutral success warning danger].freeze

      AGENT_RULES = [
        "columns: is a list of { key:, label:, format:, align:, sortable:, priority:, width: }; format is { kind: text|number|currency|percent|delta|date|boolean|link|badge|list, ... } with the original's keys in snake_case.",
        "rows: is a list of hashes keyed by column key; a nil value prints a muted none and sorts last in both directions.",
        "sort: is { key:, direction: asc|desc } or nil; the server renders that order and the browser takes over from there."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :sort_key, from: :sort_key_value
            value :sort_direction, from: :sort_direction_value
            value :locale, from: :locale_value
            value :relative_to, from: :relative_to_value, if: :relative_to_given?
          end
        end
      end

      option :columns, ActiveModel::Type::Value.new, required: true, doc: "The columns, each { key:, label:, format:, align:, sortable:, priority:, width: }."
      option :rows, ActiveModel::Type::Value.new, default: [], doc: "The rows, hashes keyed by column key."
      option :row_key, ActiveModel::Type::Value.new, default: nil, doc: "The row field that identifies a row (written as data-row-key)."
      option :caption, :string, default: nil, doc: "A screen-reader caption for the table."
      option :sort, ActiveModel::Type::Value.new, default: nil, doc: "The sort the server renders: { key:, direction: \"asc\" | \"desc\" }."
      option :locale, :string, default: "en-US", doc: "The formatting locale: dates in the browser; the server writes en-US."
      option :empty_message, :string, default: "No rows", doc: "What an empty table says."
      option :relative_to, ActiveModel::Type::Value.new, default: nil,
                           doc: "Epoch ms relative dates count from; when nil, the viewer's clock, kept current on a timer."

      part "assistant-ui-elements-data-table", "The root, a container"
      part "assistant-ui-elements-data-table-table", "The table, shown from the container's md width"
      part "assistant-ui-elements-data-table-sort", "A sortable header's button, data-key the column key"
      part "assistant-ui-elements-data-table-row", "One table row, carrying data-index and data-rank-<column>"
      part "assistant-ui-elements-data-table-card", "One card in the narrow list, carrying the same ranks"
      part "assistant-ui-elements-data-table-cell", "One value, a td or a card's dd"
      part "assistant-ui-elements-data-table-date", "A date value: data-date the value as given, data-date-style date, datetime or relative"
      part "assistant-ui-elements-data-table-badge", "A badge value", states: { "data-tone" => { condition: "the badge's tone", values: TONES } }
      part "assistant-ui-elements-data-table-empty", "The empty message, role status"
      part "assistant-ui-elements-data-table-announcement", "The polite live region the sort announces into"

      def sort_key_value = active_sort ? active_sort[:key] : ""

      def sort_direction_value = active_sort ? active_sort[:direction] : ""

      def locale_value = locale.presence || "en-US"

      def relative_to_given? = relative_to.is_a?(Numeric)

      def relative_to_value = relative_to

      private

      def cols
        @cols ||= Array(columns).map do |column|
          column = column.to_h.symbolize_keys
          format = (column[:format] || {}).to_h.symbolize_keys
          format[:kind] = KINDS.include?(format[:kind].to_s) ? format[:kind].to_s : "text"
          format[:tones] = format[:tones].to_h.to_h { |name, tone| [ name.to_s, tone.to_s ] } if format[:tones]
          column.merge(key: column[:key].to_s, label: column[:label].to_s, format:)
        end
      end

      def items = @items ||= Array(rows).map { |row| row.to_h.transform_keys(&:to_s) }

      def active_sort
        return @active_sort if defined?(@active_sort)

        given = sort&.to_h&.symbolize_keys
        @active_sort = if given && cols.any? { |c| c[:key] == given[:key].to_s } && %w[asc desc].include?(given[:direction].to_s)
                         { key: given[:key].to_s, direction: given[:direction].to_s }
        end
      end

      def sort_column = active_sort && cols.find { |c| c[:key] == active_sort[:key] }

      def direction_for(column) = active_sort && active_sort[:key] == column[:key] ? active_sort[:direction] : nil

      def sortable?(column) = column[:sortable] != false

      def primary_column = cols.find { |c| c[:priority].to_s == "primary" } || cols.first

      def secondary_columns = cols.reject { |c| c.equal?(primary_column) }

      def relative_ms = relative_to.is_a?(Numeric) ? relative_to : (Time.now.to_r * 1000)

      # [row, index] in the sort the server renders, as the original sorts:
      # empties last whichever the direction, ties by the original order.
      def sorted
        @sorted ||= begin
          indexed = items.each_with_index.to_a
          column = sort_column
          if column
            key = column[:key]
            indexed.sort do |(a, i), (b, j)|
              result = Values.compare(a[key], b[key], column[:format])
              if result.zero? then i <=> j
              elsif Values.empty?(a[key]) || Values.empty?(b[key]) then result
              else active_sort[:direction] == "asc" ? result : -result
              end
            end
          else
            indexed
          end
        end
      end

      # Dense ranks per sortable column (equal values share one; an empty
      # value is "empty"), so the browser re-sorts without the values.
      def ranks
        @ranks ||= cols.each_with_index.select { |column, _| sortable?(column) }.to_h do |column, c|
          key = column[:key]
          order = items.each_index.reject { |i| Values.empty?(items[i][key]) }
                       .sort { |i, j| (r = Values.compare(items[i][key], items[j][key], column[:format])).zero? ? i <=> j : r }
          rank = Array.new(items.length, "empty")
          order.each_with_index do |i, n|
            rank[i] = n.zero? ? 0 : rank[order[n - 1]] + (Values.compare(items[order[n - 1]][key], items[i][key], column[:format]).zero? ? 0 : 1)
          end
          [ c, rank ]
        end
      end

      def row_data(index, slot)
        data = { slot:, index: }
        key = row_key && items[index][row_key.to_s]
        data[:row_key] = Values.text(key) unless key.nil?
        ranks.each { |c, rank| data[:"rank-#{c}"] = rank[index] }
        data
      end

      def end_aligned?(column) = (column[:align] || (Values.numeric_format?(column[:format]) ? "end" : "start")).to_s == "end"

      def cell_class(column) = class_names(css(:cell), css(:cell_end) => end_aligned?(column))

      def header_attributes(column)
        direction = direction_for(column)
        { scope: "col", "aria-sort": (direction && (direction == "asc" ? "ascending" : "descending")),
          style: (column[:width] ? "width: #{column[:width]}" : nil),
          class: class_names(SURFACES::MONO, css(:header), end_aligned?(column) ? "text-end" : "text-start") }
      end

      def header_content(column, index)
        return column[:label] unless sortable?(column)

        direction = direction_for(column)
        element_tag(:button, type: "button", "aria-label": "Sort by #{column[:label]}", class: css(:sort),
                    data: { slot: "assistant-ui-elements-data-table-sort", key: column[:key], column: index, label: column[:label] }) do
          safe_join([ column[:label], (arrow(direction) if direction) ].compact)
        end
      end

      def arrow(direction) = element_tag(:span, direction == "asc" ? "↑" : "↓", "aria-hidden": "true", class: "ms-1")

      def none = element_tag(:span, "none", class: "text-muted-foreground")

      # The original's Value for one column of one row.
      def value_for(column, row)
        value = row[column[:key]]
        return none if Values.empty?(value)

        format = column[:format]
        case format[:kind]
        when "number", "currency", "percent", "delta"
          return Values.text(value) unless Values.number?(value)

          numeric_value(format, value)
        when "date" then date_value(format, value)
        when "boolean"
          return Values.text(value) unless Values.boolean?(value)

          value ? (format[:true_label] || "Yes") : (format[:false_label] || "No")
        when "link" then link_value(format, row, value)
        when "badge" then badge_value(format, value)
        when "list" then value.is_a?(Array) ? list_value(format, value) : Values.text(value)
        else Values.text(value)
        end
      end

      def numeric_value(format, number)
        case format[:kind]
        when "number" then Values.with_unit(formatted(number) { Values.number_text(number, format) }, format[:unit])
        when "currency" then formatted(number) { Values.currency_text(number, format) }
        when "percent" then formatted(number) { Values.percent_text(number, format) }
        else delta_value(format, number)
        end
      end

      def formatted(value)
        yield
      rescue Values::Unformattable
        Values.text(value)
      end

      def delta_value(format, number)
        direction = if number.positive? then "↑" elsif number.negative? then "↓" else "→" end
        good = number.zero? || number.positive? == (format.key?(:up_is_good) ? format[:up_is_good] != false : true)
        tone = if number.zero? then "text-muted-foreground" elsif good then "text-success" else "text-destructive" end
        element_tag(:span, "#{direction} #{Values.with_unit(Values.delta_text(number, format), format[:unit])}", class: tone)
      end

      def date_value(format, value)
        time = Values.as_date(value)
        return Values.text(value) unless time

        style = format[:style].to_s
        element_tag(:span, Values.date_label(time, style, relative_ms), title: Values.iso(time),
                           data: { slot: "assistant-ui-elements-data-table-date", date: Values.text(value),
                                   date_style: %w[datetime relative].include?(style) ? style : "date" })
      end

      def link_value(format, row, value)
        target = format[:href_key] ? row[format[:href_key].to_s] : value
        href = HREF.safe_href(target.is_a?(String) ? target : nil)
        return Values.text(value) unless href

        if href.match?(/\Ahttps?:/)
          link_to(href, target: "_blank", rel: "noopener noreferrer", class: "underline underline-offset-2") do
            safe_join([ Values.text(value), element_tag(:span, " (opens in a new tab)", class: "sr-only") ])
          end
        else
          link_to(Values.text(value), href, class: "underline underline-offset-2")
        end
      end

      def badge_value(format, value)
        tone = format[:tones]&.fetch(Values.text(value), nil)
        tone = "neutral" unless TONES.include?(tone)
        element_tag(:span, Values.text(value), class: class_names(css(:badge), css(:"badge_#{tone}")),
                    data: { slot: "assistant-ui-elements-data-table-badge", tone: })
      end

      def list_value(format, value)
        max = [ 0, (format[:max].is_a?(Numeric) ? format[:max] : value.length).floor ].max
        shown = value.first(max)
        element_tag(:span, class: "flex flex-wrap gap-1") do
          chips = shown.map { |item| element_tag(:span, Values.text(item), class: css(:chip)) }
          chips << element_tag(:span, "+#{value.length - shown.length}", class: css(:more)) if value.length > shown.length
          safe_join(chips)
        end
      end
    end
  end
end

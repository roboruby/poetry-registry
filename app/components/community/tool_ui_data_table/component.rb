# frozen_string_literal: true

module Community
  module ToolUiDataTable
    # A tool call's rows as a sortable table: a bordered table when its
    # container is wide enough, a stack of cards below that (the first two
    # columns on each card, the rest behind an accordion), or either one
    # always. Cells format as numbers, currency, percentages, deltas,
    # dates, status and tone badges, booleans, links and chip lists. A
    # header press cycles its column through ascending, descending and
    # unsorted in the browser; the server renders the default sort.
    #
    # Adapted from tool-ui's data-table (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui. Columns and rows
    # take the tool's payload as it comes, camelCase keys and all.
    #
    # @example A tool's stock quotes
    #   <%= tool_ui_data_table(columns: payload["columns"], data: payload["data"], row_id_key: "symbol",
    #                          default_sort: { by: "change", direction: "desc" }) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_data_table

      LAYOUTS = %i[auto table cards].freeze
      NUMERIC_KINDS = %w[number currency percent delta].freeze
      TONE_VARIANTS = { "success" => :success, "warning" => :warning, "info" => :info,
                        "danger" => :destructive, "neutral" => :outline }.freeze
      CURRENCY_UNITS = { "USD" => "$", "EUR" => "€", "GBP" => "£", "JPY" => "¥", "CNY" => "¥", "INR" => "₹",
                         "KRW" => "₩", "CAD" => "CA$", "AUD" => "A$" }.freeze

      Column = Struct.new(:key, :label, :abbr, :sortable, :align, :width, :priority, :hide_on_mobile, :format,
                          keyword_init: true) do
        def kind = format[:kind].to_s
        def numeric? = NUMERIC_KINDS.include?(kind)
      end

      AGENT_RULES = [
        "columns: is the tool's column list ({ key:, label:, format: { kind: ... } }); data: its rows, keyed by column key.",
        "Sorting runs in the browser; default_sort: { by:, direction: } is the order the server renders.",
        "layout: :auto shows the table in a container 28rem or wider and cards below it."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-data-table" do
            register
            value :sort_by, from: :sort_by
            value :direction, from: :sort_direction
            value :keys, from: :sort_keys
            value :labels, from: :column_labels
            value :locale
            action :sort, on: :click
          end
        end
        on :row do
          controller(:"community--tool-ui-data-table") { target :row }
        end
        on :head do
          controller(:"community--tool-ui-data-table") { target :head }
        end
        on :announcement do
          controller(:"community--tool-ui-data-table") { target :announcement }
        end
      end

      option :columns, ActiveModel::Type::Value.new, default: [].freeze,
             doc: "The columns: { key:, label:, abbr:, sortable:, align:, width:, priority:, hide_on_mobile:, format: }."
      option :data, ActiveModel::Type::Value.new, default: [].freeze, doc: "The rows, each a hash keyed by column key."
      option :row_id_key, :string, doc: "The column whose value identifies a row."
      option :default_sort, ActiveModel::Type::Value.new, doc: "The initial order: { by:, direction: :asc or :desc }."
      option :layout, :symbol, default: :auto, doc: "auto (table when wide, cards when narrow), table or cards."
      option :empty_message, :string, default: "No data available", doc: "Shown when there are no rows."
      option :max_height, :string, doc: "Caps the table's height (any CSS length); it scrolls inside."
      option :locale, :string, default: "en-US", doc: "The locale the browser sorts text with."

      validates :layout, inclusion: { in: LAYOUTS }

      part "tool-ui-data-table", "The root: the table layout, the card layout and the sort announcement"
      part "tool-ui-data-table-table", "The bordered scroll frame around the table"
      part "tool-ui-data-table-cards", "The stack of row cards"
      part "tool-ui-data-table-card", "One row's card when no column sits behind a toggle (otherwise each row is a collapsible)"

      def root_attributes
        super({ "data-layout" => layout.to_s })
      end

      private

      def dom_id = @dom_id ||= poetry_instance_id("tool-ui-data-table")

      def column_defs
        @column_defs ||= Array(columns).map do |column|
          column = column.to_h.transform_keys { it.to_s.underscore.to_sym }
          format = (column[:format] || {}).to_h.transform_keys { it.to_s.underscore.to_sym }
          Column.new(key: column[:key].to_s, label: column[:label].to_s, abbr: column[:abbr].presence,
                     sortable: column[:sortable] != false, align: column[:align]&.to_s, width: column[:width],
                     priority: column[:priority]&.to_s, hide_on_mobile: column[:hide_on_mobile] == true, format:)
        end
      end

      def raw_rows = @raw_rows ||= Array(data).map { |row| row.to_h.transform_keys(&:to_s) }

      def sort_by = default_sort && sort_direction.present? ? fetch(default_sort, :by).to_s : ""

      def sort_direction
        direction = default_sort && fetch(default_sort, :direction).to_s
        %w[asc desc].include?(direction) ? direction : ""
      end

      def fetch(hash, key) = hash.to_h[key] || hash.to_h[key.to_s]

      # [index, row] in the order the server renders, the index being the
      # row's place in data: (what the browser sorts back to).
      def rows
        @rows ||= begin
          indexed = raw_rows.each_with_index.map { |row, index| [ index, row ] }
          if sort_by.present?
            nils, rest = indexed.partition { |(_, row)| row[sort_by].nil? }
            flip = sort_direction == "desc" ? -1 : 1
            rest.sort { |(ia, a), (ib, b)| (compare(a[sort_by], b[sort_by]) * flip).nonzero? || ia <=> ib } + nils
          else
            indexed
          end
        end
      end

      def compare(a, b)
        return 0 if a.nil? && b.nil?
        return 1 if a.nil?
        return -1 if b.nil?
        return a <=> b if a.is_a?(Numeric) && b.is_a?(Numeric)
        return (a ? 1 : 0) <=> (b ? 1 : 0) if [ true, false ].include?(a) && [ true, false ].include?(b)
        return a.size <=> b.size if a.is_a?(Array) && b.is_a?(Array)

        na = numeric_like(a.to_s)
        nb = numeric_like(b.to_s)
        return na <=> nb if na && nb

        a.to_s.casecmp(b.to_s)
      end

      def numeric_like(text)
        s = text.delete("$€£¥%,").strip
        Float(s, exception: false)
      end

      def sort_keys = column_defs.select(&:sortable).to_h { |column| [ column.key, raw_rows.map { it[column.key] } ] }

      def column_labels = column_defs.to_h { [ it.key, it.label ] }

      def table_layout_class = { auto: css(:table_layout), table: css(:table_only), cards: css(:hidden) }.fetch(layout)

      def cards_layout_class = { auto: css(:cards_layout), table: css(:hidden), cards: nil }.fetch(layout)

      def align_for(column, index, value = nil)
        column.align.presence || (index.zero? ? "left" : (column.numeric? || value.is_a?(Numeric) ? "right" : "left"))
      end

      def align_class(align) = { "right" => css(:right), "center" => css(:center) }[align]

      def label_class(align) = css(align.to_sym)

      def sorted?(column) = column.key == sort_by

      def sort_icon(column)
        return "⇅" unless sorted?(column)

        sort_direction == "asc" ? "↑" : "↓"
      end

      def aria_sort(column)
        return unless sorted?(column)

        sort_direction == "asc" ? "ascending" : "descending"
      end

      def sort_label(column)
        "Sort by #{column.label}" + (sorted?(column) ? " (#{aria_sort(column)})" : "")
      end

      def tooltip?(column) = column.abbr.present? || column.label.length > 15

      def head_attributes(column, index)
        classes = [ Poetry::Ui::Table::Style.css(:head), align_class(align_for(column, index)),
                   (css(:head_first) if index.zero?), (css(:head_last) if index == column_defs.size - 1) ]
        { scope: "col", class: classes.compact.join(" "), style: (column.width && "width: #{column.width}"),
          "aria-sort" => aria_sort(column), "data-slot" => "table-head", "data-key" => column.key,
          **stimulus_attributes_for(:head) }.compact
      end

      def sort_button_options(column, index, data: {})
        align = align_for(column, index)
        classes = [ css(:sort_button), label_class(align), (css(:sort_button_first) if index.zero?),
                   (css(:sort_button_last) if index == column_defs.size - 1) ]
        { variant: :ghost, size: :sm, disabled: !column.sortable, class: classes.compact.join(" "),
          "aria-label" => sort_label(column), data: data.merge(sort_key: column.key) }
      end

      # The mobile split: unprioritized columns fill the first two primary
      # places, the rest go behind the accordion.
      def mobile_columns
        @mobile_columns ||= begin
          primary = []
          secondary = []
          visible = 0
          column_defs.each do |column|
            next if column.hide_on_mobile || column.priority == "tertiary"

            if column.priority == "primary" then primary << column
            elsif column.priority == "secondary" then secondary << column
            else
              (visible < 2 ? primary : secondary) << column
              visible += 1
            end
          end
          { primary:, secondary: }
        end
      end

      def row_label(row, position)
        primary = mobile_columns[:primary].first
        "Row #{position + 1}: #{primary ? row[primary.key] : ""}"
      end

      # One row's card with columns behind a toggle: a collapsible in the
      # accordion's classes. Its header is built here, which the accordion
      # does not allow, so the toggle can sit beside the summary.
      def card_options(row, position, source_index)
        { class: Poetry::Ui::Accordion::Style.css(:item, class: css(:card_item)), content_class: css(:card_panel),
          role: "listitem", "aria-label" => row_label(row, position), "data-index" => source_index,
          **stimulus_attributes_for(:row) }
      end

      def cards_description
        text = "Table data shown as expandable cards. Each card represents one row."
        column_defs.any? ? "#{text} Columns: #{column_defs.map(&:label).join(", ")}." : text
      end

      # A cell's value, formatted by its column's format.
      def formatted(value, column, row)
        return content_tag(:span, "—", class: css(:blank)) if value.nil? || value == ""

        options = column.format
        case column.kind
        when "delta" then delta(value.to_f, options)
        when "status" then status_badge(value.to_s, options)
        when "currency" then numeric_span(currency(value.to_f, options))
        when "percent" then numeric_span(percent(value.to_f, options))
        when "date" then date(value, options)
        when "boolean" then boolean_badge(value, options)
        when "link" then link(value.to_s, options, row)
        when "number" then numeric_span(number(value.to_f, options))
        when "badge" then tone_badge(value.to_s, fetch(options[:color_map] || {}, value.to_s))
        when "array" then chips(value, options)
        else value.to_s
        end
      end

      def numeric_span(text) = content_tag(:span, text, class: css(:numeric))

      def fixed(value, decimals) = number_with_precision(value, precision: decimals, delimiter: ",")

      def delta(value, options)
        decimals = options.fetch(:decimals, 2)
        up_is_positive = options.fetch(:up_is_positive, true)
        good = up_is_positive ? value.positive? : value.negative?
        bad = up_is_positive ? value.negative? : value.positive?
        formatted = fixed(value.abs, decimals)
        sign = options.fetch(:show_sign, true) && !value.zero? ? (value.negative? ? "-" : "+") : ""
        tone = good ? :delta_good : (bad ? :delta_bad : :delta_flat)
        content_tag(:span, class: css(tone)) do
          arrow = value.zero? ? "" : content_tag(:span, value.positive? ? "↑" : "↓", class: css(:delta_arrow))
          safe_join([ "#{sign}#{formatted}", arrow ])
        end
      end

      def currency(value, options)
        code = options.fetch(:currency, "USD").to_s.upcase
        number_to_currency(value, unit: CURRENCY_UNITS.fetch(code, "#{code} "), precision: options.fetch(:decimals, 2),
                                  delimiter: ",", separator: ".")
      end

      def percent(value, options)
        numeric = options.fetch(:basis, "fraction").to_s == "fraction" ? value * 100 : value
        sign = options.fetch(:show_sign, false) && numeric >= 0 ? "+" : ""
        "#{sign}#{fixed(numeric, options.fetch(:decimals, 2))}%"
      end

      def number(value, options)
        decimals = options.fetch(:decimals, 0)
        text = if options[:compact]
                 number_to_human(value, precision: decimals, significant: false, strip_insignificant_zeros: false,
                                        format: "%n%u", units: { thousand: "K", million: "M", billion: "B", trillion: "T" })
        else
                 fixed(value, decimals)
        end
        sign = options[:show_sign] && value.positive? ? "+" : ""
        "#{sign}#{text}#{options[:unit]}"
      end

      def date(value, options)
        time = value.respond_to?(:to_time) && !value.is_a?(String) ? value.to_time : Time.zone.parse(value.to_s)
        return content_tag(:span, value.to_s, class: css(:blank)) unless time

        text = case options.fetch(:date_format, "short").to_s
        when "long" then time.strftime("%B %-d, %Y")
        when "relative" then relative(time)
        else time.strftime("%b %-d, %Y")
        end
        content_tag(:time, text, class: css(:numeric), datetime: time.iso8601, title: time.strftime("%B %-d, %Y at %I:%M %p"))
      rescue ArgumentError
        content_tag(:span, value.to_s, class: css(:blank))
      end

      def relative(time)
        seconds = (time - Time.current).to_i
        return "just now" if seconds.abs < 60
        return time.strftime("%b %-d, %Y") if seconds.abs >= 604_800

        unit, size = [ [ "minute", 60 ], [ "hour", 3600 ], [ "day", 86_400 ] ].reverse.find { |_, s| seconds.abs >= s }
        amount = (seconds.abs / size)
        return (seconds.negative? ? "yesterday" : "tomorrow") if unit == "day" && amount == 1

        words = "#{amount} #{unit.pluralize(amount)}"
        seconds.negative? ? "#{words} ago" : "in #{words}"
      end

      def status_badge(value, options)
        config = fetch(options[:status_map] || {}, value) || {}
        tone_badge(fetch(config, :label) || value, fetch(config, :tone))
      end

      def tone_badge(label, tone)
        variant = TONE_VARIANTS.fetch(tone.to_s, :outline)
        render(Poetry::Ui::Badge::Component.new(variant:)) { label.to_s }
      end

      def boolean_badge(value, options)
        labels = options[:labels] || {}
        truthy = value == true || value.to_s == "true"
        label = truthy ? (fetch(labels, :true) || "Yes") : (fetch(labels, :false) || "No")
        render(Poetry::Ui::Badge::Component.new(variant: truthy ? :secondary : :outline)) { label }
      end

      def link(value, options, row)
        href = safe_href(options[:href_key] ? row[options[:href_key].to_s].to_s : value)
        return content_tag(:span, value) unless href

        external = options[:external] == true
        attrs = { href:, class: css(:link) }
        attrs.merge!(target: "_blank", rel: "noopener noreferrer", "aria-label" => "#{value} (opens in a new tab)") if external
        content_tag(:a, **attrs) do
          safe_join([ value, (content_tag(:span, "↗", class: css(:link_external), "aria-hidden" => "true") if external) ].compact)
        end
      end

      def safe_href(href)
        candidate = href.to_s.strip
        return if candidate.empty? || candidate.start_with?("//") || candidate.match?(/[\u0000-\u001F\u007F]/)
        return candidate if candidate.start_with?("/", "./", "../", "?", "#")

        uri = URI.parse(candidate)
        candidate if uri.is_a?(URI::HTTP) && uri.host.present?
      rescue URI::InvalidURIError
        nil
      end

      def chips(value, options)
        items = value.is_a?(Array) ? value : value.to_s.split(",").map(&:strip)
        return content_tag(:span, "—", class: css(:blank)) if items.empty?

        max_visible = options.fetch(:max_visible, 3)
        visible = items.first(max_visible).map { content_tag(:span, it.nil? ? "null" : it.to_s, class: css(:chip)) }
        hidden = items.drop(max_visible)
        content_tag(:span, class: css(:chips)) do
          safe_join(visible + [ (more_tooltip(hidden) if hidden.any?) ].compact)
        end
      end

      def more_tooltip(hidden)
        render(Poetry::Ui::Tooltip::Component.new(class: css(:more_wrap))) do |tooltip|
          tooltip.with_trigger(compose: true) do |wiring|
            content_tag(:span, "+#{hidden.size} more", **wiring, tabindex: 0, class: css(:more))
          end
          hidden.map { it.nil? ? "null" : it.to_s }.join(", ")
        end
      end
    end
  end
end

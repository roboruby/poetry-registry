# frozen_string_literal: true

require "set"

module Community
  module AstryxComponentTimestamp
    # A date and time written out for people: a semantic <time> with an ISO
    # 8601 datetime, in the type scale (supporting, in the secondary colour,
    # by default). time_format: picks the words: relative ("2 hours ago"),
    # relative_short ("2h ago"), auto (relative inside a week, the date and
    # time beyond it), five dates and times for people, three system shapes
    # for logs and the Unix seconds. The server writes the finished text: an
    # absolute format in timezone_id: (else the app's zone), a relative one
    # against now: (else the time of the render).
    #
    # A relative timestamp is a tab stop, named by its words and the full
    # date, and hovering or focusing it opens Poetry's hover card above it
    # with the full time in the app's zone and a copy button. tooltip_entries:
    # gives the card its own rows (zones, formats, labels, copy buttons) and
    # gives any format a card. href: makes it a link, which is then the tab
    # stop and the card's trigger. live: true rewrites the relative words as
    # the clock moves.
    #
    # Adapted from Astryx's Timestamp (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Timestamp/ at v0.7.22: Timestamp.tsx,
    # TimestampHoverCard.tsx, formatInstant.ts, formatRelativeTime.ts and
    # tooltipEntries.ts. The original's format prop is time_format: here
    # (format would shadow Kernel#format), and its hasTooltip, isTimezoneShown,
    # isLive and isCopyable drop their prefix.
    #
    # @example A comment's time, a log line, and a time read in two zones
    #   <%= astryx_component_timestamp(value: comment.created_at, href: comment_path(comment)) %>
    #   <%= astryx_component_timestamp(value: event.at, time_format: :system_date_time, type: :code, timezone_id: "UTC") %>
    #   <%= astryx_component_timestamp(value: incident.started_at, time_format: :date_time,
    #         tooltip_entries: [{ label: "Local" }, { label: "UTC", timezone_id: "UTC", copyable: true }]) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_timestamp

      TEXT = Community::AstryxComponentText::Component

      # The formats the visible text takes.
      FORMATS = %i[relative relative_short auto date date_long date_weekday date_time time
                   system_date system_date_time system_time unix_seconds].freeze
      # The formats a card row takes: every one that names an instant, and
      # full ("February 19, 2026 at 5:00:00 PM UTC").
      ROW_FORMATS = (FORMATS - %i[relative relative_short auto] + %i[full]).freeze
      # The text options, the Text item's vocabulary.
      TYPES = TEXT::TYPES
      SIZES = TEXT::SIZES
      COLORS = TEXT::COLORS
      WEIGHTS = TEXT::WEIGHTS

      MINUTE = 60
      HOUR = 3600
      DAY = 86_400
      MONTH = 30 * DAY
      YEAR = 365 * DAY
      # A future time this close is clock skew, and reads "now".
      SKEW = 30

      # The relative units, their long and narrow English words.
      UNITS = { second: %w[second s], minute: %w[minute m], hour: %w[hour h], day: %w[day d],
                month: %w[month mo], year: %w[year y] }.freeze

      # The short zone names English writes, each at the offset it means;
      # any other zone is written as its GMT offset.
      SHORT_ZONES = {
        "EST" => -18_000, "EDT" => -14_400, "CST" => -21_600, "CDT" => -18_000, "MST" => -25_200,
        "MDT" => -21_600, "PST" => -28_800, "PDT" => -25_200, "AKST" => -32_400, "AKDT" => -28_800,
        "HST" => -36_000, "HDT" => -32_400, "AST" => -14_400, "ADT" => -10_800, "GMT" => 0
      }.freeze
      # The long zone names English writes, by abbreviation and offset; any
      # other zone is written as its GMT offset.
      LONG_ZONES = {
        %w[EST -18000] => "Eastern Standard Time", %w[EDT -14400] => "Eastern Daylight Time",
        %w[CST -21600] => "Central Standard Time", %w[CDT -18000] => "Central Daylight Time",
        %w[MST -25200] => "Mountain Standard Time", %w[MDT -21600] => "Mountain Daylight Time",
        %w[PST -28800] => "Pacific Standard Time", %w[PDT -25200] => "Pacific Daylight Time",
        %w[AKST -32400] => "Alaska Standard Time", %w[AKDT -28800] => "Alaska Daylight Time",
        %w[HST -36000] => "Hawaii-Aleutian Standard Time", %w[HDT -32400] => "Hawaii-Aleutian Daylight Time",
        %w[AST -14400] => "Atlantic Standard Time", %w[ADT -10800] => "Atlantic Daylight Time",
        %w[NST -12600] => "Newfoundland Standard Time", %w[NDT -9000] => "Newfoundland Daylight Time",
        %w[UTC 0] => "Coordinated Universal Time", %w[GMT 0] => "Greenwich Mean Time",
        %w[BST 3600] => "British Summer Time", %w[IST 3600] => "Irish Standard Time",
        %w[WET 0] => "Western European Standard Time", %w[WEST 3600] => "Western European Summer Time",
        %w[CET 3600] => "Central European Standard Time", %w[CEST 7200] => "Central European Summer Time",
        %w[EET 7200] => "Eastern European Standard Time", %w[EEST 10800] => "Eastern European Summer Time",
        %w[MSK 10800] => "Moscow Standard Time", %w[SAST 7200] => "South Africa Standard Time",
        %w[PKT 18000] => "Pakistan Standard Time", %w[IST 19800] => "India Standard Time",
        %w[CST 28800] => "China Standard Time", %w[HKT 28800] => "Hong Kong Standard Time",
        %w[AWST 28800] => "Australian Western Standard Time", %w[JST 32400] => "Japan Standard Time",
        %w[KST 32400] => "Korean Standard Time", %w[ACST 34200] => "Australian Central Standard Time",
        %w[ACDT 37800] => "Australian Central Daylight Time", %w[AEST 36000] => "Australian Eastern Standard Time",
        %w[AEDT 39600] => "Australian Eastern Daylight Time", %w[NZST 43200] => "New Zealand Standard Time",
        %w[NZDT 46800] => "New Zealand Daylight Time"
      }.freeze

      AGENT_RULES = [
        "time_format: (never format:) picks the words: auto (the default) shows \"2 hours ago\" inside a week and the date and time beyond it.",
        "Pass timezone_id: for an absolute time that must read the same for everyone (a log, an incident); else it is the app's zone.",
        "tooltip_entries: [{ label:, timezone_id:, time_format:, copyable: }] gives the hover card its rows, and gives an absolute format a card.",
        "With a hover card the root sits in Poetry's hover card, whose root is a div: put it in a div or a span, never inside a <p>."
      ].freeze

      use_stimulus do
        on :live do
          controller :"community--astryx-component-timestamp" do
            register
            value :instant, from: :iso_instant
            value :relative, from: :relative_style
            value :threshold, from: :live_threshold
            value :fallback, from: :live_fallback
            value :label, from: :live_label
          end
        end
        on :time do
          controller(:"community--astryx-component-timestamp") { target :time }
        end
        on :card do
          controller :"community--astryx-component-timestamp" do
            register
            value :copied, from: :copied_text
            value :failed, from: :failed_text
          end
        end
        on :copy do
          controller :"community--astryx-component-timestamp" do
            target :copy
            action :copy, on: :click
          end
        end
        on :status do
          controller(:"community--astryx-component-timestamp") { target :status }
        end
      end

      option :value, ActiveModel::Type::Value.new, required: true,
                                                    doc: "The instant: a Time, a Date, Unix seconds (milliseconds from 1e12) or an ISO 8601 string."
      option :time_format, :symbol, default: :auto,
                                    doc: "The words: relative, relative_short, auto, date, date_long, date_weekday, date_time, time, " \
                                         "system_date, system_date_time, system_time or unix_seconds."
      option :timezone_id, :string, doc: "The IANA zone the absolute formats are written in (\"UTC\", \"America/Los_Angeles\"); the app's zone when blank or \"local\"."
      option :auto_threshold, :integer, default: 7 * DAY, doc: "Seconds within which auto writes relative words; beyond them, the date and time."
      option :now, ActiveModel::Type::Value.new, doc: "The instant relative and auto measure from; the time of the render when blank."
      option :tooltip, :boolean, default: true, doc: "Opens the hover card with the full time on hover and on keyboard focus (relative words, or any format with tooltip_entries)."
      option :tooltip_entries, ActiveModel::Type::Value.new, default: [],
                                                             doc: "The card's rows: hashes of label:, timezone_id:, time_format: (full by default) and copyable:."
      option :timezone_shown, :boolean, default: false, doc: "Writes the zone's abbreviation after date_time and time."
      option :live, :boolean, default: false, doc: "Rewrites relative words as the clock moves."
      option :type, :symbol, default: :supporting, doc: "The Text type: body, large, label, supporting, code, display_1-3 or inherit."
      option :size, :symbol, doc: "A size of the Text scale over the type's."
      option :color, :symbol, default: :secondary, doc: "The colour role: primary, secondary, disabled, placeholder, accent or inherit."
      option :weight, :symbol, doc: "A weight over the type's: normal, medium, semibold, bold."
      option :href, :string, doc: "Makes the timestamp a link to this address; the link is the tab stop and the card's trigger."
      option :target, :string, doc: "The link's target; _blank adds noopener noreferrer to rel."
      option :rel, :string, doc: "The link's rel."

      validates :time_format, inclusion: { in: FORMATS }
      validates :type, inclusion: { in: TYPES }
      validates :size, inclusion: { in: SIZES }, allow_nil: true
      validates :color, inclusion: { in: COLORS }
      validates :weight, inclusion: { in: WEIGHTS }, allow_nil: true

      part "astryx-component-timestamp", "The Text item's span round the <time> (or the link round it); with a card it sits in " \
                                         "Poetry's hover card, a display: contents div",
           states: {
             "data-format" => { condition: "always - the format the text is written in", values: (FORMATS - %i[auto]).map(&:to_s) },
             "data-type" => "always - the Text type", "data-color" => "always - the colour role"
           }
      part "astryx-component-timestamp-card", "The card's body inside the hover card's panel: the rows and a status line"
      part "astryx-component-timestamp-rows", "The card's <dl> grid: an optional label column, the values, and a copy column",
           states: { "data-columns" => { condition: "always", values: %w[label-value-action label-value value-action value] } }
      part "astryx-component-timestamp-status", "The card's visually hidden status line, which says a copy happened " \
                                                "(a copy button is Poetry's button with data-astryx-component-timestamp-copy, " \
                                                "and data-copied true or false for 1.5s after a copy)"

      # Logs a value that is not a date; the component then renders nothing.
      # @api private
      def before_render
        Rails.logger&.warn("astryx_component_timestamp could not read #{value.inspect} as a date; rendering nothing") unless instant
      end

      # Nothing for a value that is not a date.
      # @api private
      def render? = !instant.nil?

      # The text, inside Poetry's hover card when it has a card.
      # @api private
      def call
        return text_element unless card?

        render(Poetry::Ui::HoverCard::Component.new(side: :top, open_delay: 300, close_delay: 200, class: css(:hover_card),
                                                    content_class: css(:panel))) do |hover|
          hover.with_trigger(compose: true, href: linked? ? href : nil) { |wiring| text_element(wiring) }
          card_body
        end
      end

      private

      # --- the instant ---

      # The value as a UTC Time, or nil.
      def instant
        return @instant if defined?(@instant)

        @instant = parse(value)
      end

      def parse(raw)
        case raw
        when ActiveSupport::TimeWithZone, Time, DateTime then raw.to_time.utc
        when Date then Time.utc(raw.year, raw.month, raw.day)
        when Numeric then parse_number(raw)
        when String then parse_string(raw.strip)
        end
      rescue ArgumentError, RangeError, TypeError
        nil
      end

      # Seconds, or milliseconds from 1e12, as the original reads a number.
      def parse_number(number)
        return if number.respond_to?(:finite?) && !number.finite?

        Time.at(number < 1e12 ? number : number / 1000.0).utc
      end

      # ISO 8601; a bare date is midnight UTC, as a browser reads it; any
      # other text is read in the app's zone.
      def parse_string(text)
        return if text.empty?
        return Time.utc(*text.split("-").map(&:to_i)) if text.match?(/\A\d{4}-\d{2}-\d{2}\z/)

        Time.iso8601(text).utc
      rescue ArgumentError
        host_zone.parse(text)&.utc
      end

      def reference_now = @reference_now ||= (now.nil? ? Time.current : parse(now) || Time.current).utc

      # Seconds from the instant to now, rounded; positive in the past.
      def diff = @diff ||= (reference_now.to_r - instant.to_r).round

      # --- formats ---

      # auto as relative or date_time, by the threshold.
      def effective_format
        @effective_format ||= if time_format == :auto
                                diff.abs <= auto_threshold ? :relative : :date_time
        else
                                time_format
        end
      end

      def relative? = %i[relative relative_short].include?(effective_format)

      def display_text
        @display_text ||= if relative?
                            relative_words(effective_format == :relative_short)
        else
                            write(effective_format, zone_for(display_zone_id), zone_shown: timezone_shown)
        end
      end

      # The original's tiers and English words: "now" inside ten seconds (or
      # thirty ahead), then seconds, minutes, hours, days, 30-day months and
      # 365-day years, rounded down; the long form says "yesterday".
      def relative_words(narrow)
        size = diff.abs
        return t("community.astryx_component_timestamp.now", default: "now") if size < 10 || (diff.negative? && size <= SKEW)

        unit, count = tier(size)
        return t("community.astryx_component_timestamp.yesterday", default: "yesterday") if !narrow && unit == :day && count == 1 && diff.positive?

        long, short = UNITS.fetch(unit)
        words = narrow ? "#{count}#{short}" : "#{count} #{long}#{"s" unless count == 1}"
        diff.positive? ? "#{words} ago" : "in #{words}"
      end

      def tier(size)
        if size < MINUTE then [ :second, size ]
        elsif size < HOUR then [ :minute, size / MINUTE ]
        elsif size < DAY then [ :hour, size / HOUR ]
        elsif size < MONTH then [ :day, size / DAY ]
        elsif size < YEAR then [ :month, size / MONTH ]
        else [ :year, size / YEAR ]
        end
      end

      # One absolute format in one zone, in English.
      def write(format_name, zone, zone_shown: false, long_zone: false)
        local = instant.in_time_zone(zone)
        case format_name
        when :full then "#{local.strftime("%B %-d, %Y at %-l:%M:%S %p")} #{long_zone ? long_zone_name(local) : short_zone_name(local)}"
        when :date then local.strftime("%b %-d, %Y")
        when :date_long then local.strftime("%B %-d, %Y")
        when :date_weekday then local.strftime("%a, %b %-d, %Y")
        when :date_time then zoned(local.strftime("%b %-d, %Y, %-l:%M %p"), local, zone_shown)
        when :time then zoned(local.strftime("%-l:%M %p"), local, zone_shown)
        when :system_date then local.strftime("%Y-%m-%d")
        when :system_date_time then local.strftime("%Y-%m-%d %H:%M:%S")
        when :system_time then local.strftime("%H:%M:%S")
        when :unix_seconds then instant.to_i.to_s
        end
      end

      def zoned(text, local, shown) = shown ? "#{text} #{short_zone_name(local)}" : text

      def short_zone_name(local)
        abbreviation = local.zone.to_s
        return "UTC" if abbreviation == "UTC"
        return abbreviation if SHORT_ZONES[abbreviation] == local.utc_offset

        gmt(local.utc_offset)
      end

      def long_zone_name(local)
        LONG_ZONES.fetch([ local.zone.to_s, local.utc_offset.to_s ]) { gmt(local.utc_offset, long: true) }
      end

      # "GMT+9", "GMT+5:30"; the long form "GMT+09:00".
      def gmt(offset, long: false)
        return "GMT" if offset.zero?

        hours, minutes = offset.abs.divmod(HOUR)
        minutes /= MINUTE
        sign = offset.negative? ? "-" : "+"
        return format("GMT%s%02d:%02d", sign, hours, minutes) if long

        minutes.zero? ? "GMT#{sign}#{hours}" : format("GMT%s%d:%02d", sign, hours, minutes)
      end

      # --- zones ---

      def host_zone = Time.zone || ActiveSupport::TimeZone["UTC"]

      # The zone timezone_id: names, or nil for the app's own.
      def display_zone_id = defined?(@display_zone_id) ? @display_zone_id : (@display_zone_id = resolve_zone(timezone_id, "timezone_id"))

      # A zone the app can read, or nil (the app's zone) for blank, "local"
      # and an unknown name, which is logged.
      def resolve_zone(name, context)
        return if name.blank? || name.to_s.casecmp?("local")
        return name.to_s if ActiveSupport::TimeZone[name.to_s]

        Rails.logger&.warn("astryx_component_timestamp: unknown time zone #{name.to_s.inspect} in #{context}; using the app's zone")
        nil
      end

      def zone_for(name) = name ? ActiveSupport::TimeZone[name] : host_zone

      # --- the card ---

      # The entries as symbol-keyed hashes; one hash is one entry.
      def entries
        @entries ||= (tooltip_entries.is_a?(Hash) ? [ tooltip_entries ] : Array(tooltip_entries)).map { |entry| entry.to_h.symbolize_keys }
      end

      def card? = tooltip && (relative? || entries.any?)

      def linked? = href.present?

      # The rows: the entries, or one copyable row of the full time in the
      # app's zone.
      def lines
        @lines ||= entries.empty? ? [ default_line ] : entry_lines
      end

      def default_line
        { value: write(:full, host_zone), zone_name: long_zone_name(instant.in_time_zone(host_zone)), copyable: true }
      end

      # Each entry in its zone (its own, else timezone_id:, else the app's)
      # and format (full by default). A date_time or time row carries its
      # zone's abbreviation where the card shows more than one zone or the
      # row names one.
      def entry_lines
        zones = entries.map { |entry| entry[:timezone_id].nil? ? display_zone_id : resolve_zone(entry[:timezone_id], "tooltip_entries") }
        keys = zones.to_set { |zone| zone ? zone.downcase : "local" }
        keys << display_zone_id.downcase if display_zone_id
        entries.each_with_index.map do |entry, index|
          row_format = (entry[:time_format] || :full).to_sym
          row_format = :full unless ROW_FORMATS.include?(row_format)
          zone = zone_for(zones[index])
          shown = %i[date_time time].include?(row_format) && (keys.size > 1 || !zones[index].nil?)
          { label: entry[:label].presence, copyable: entry[:copyable] == true,
            zone_name: long_zone_name(instant.in_time_zone(zone)), value: write(row_format, zone, zone_shown: shown) }
        end
      end

      def label_column? = lines.any? { _1[:label] }

      def action_column? = lines.any? { _1[:copyable] }

      def columns
        [ ("label" if label_column?), "value", ("action" if action_column?) ].compact.join("-")
      end

      # The card's body: the rows, and a status line that hears a copy.
      def card_body
        body = [ element_tag(:dl, safe_join(lines.map { row(_1) }), **rows_attributes) ]
        body << element_tag(:span, "", **element_attributes(:status, { "role" => "status", "class" => css(:status) }, stimulus: :status)) if action_column?
        attrs = element_attributes(:card, { "class" => css(:card) }, stimulus: action_column? ? :card : false)
        element_tag(:div, safe_join(body), **attrs)
      end

      def rows_attributes
        element_attributes(:rows, { "class" => css(:rows, class: Style::GRID.fetch(columns)), "data-columns" => columns }, stimulus: false)
      end

      # One row: its label (or its zone's name, out of sight) and its value,
      # with the copy cell where the card has one.
      def row(line)
        name = if label_column?
                 element_tag(:dt, line[:label] || hidden(line[:zone_name]), class: css(:label))
        else
                 render(Community::AstryxComponentVisuallyHidden::Component.new(as: :dt)) { line[:zone_name] }
        end
        value_cell = if action_column?
                       element_tag(:dd, safe_join([ tag.span(line[:value]), tag.span(line[:copyable] ? copy_button(line[:value]) : "", class: css(:action)) ]),
                                   class: css(:value, class: css(:value_cells)))
        else
                       element_tag(:dd, line[:value], class: css(:value))
        end
        tag.div(safe_join([ name, value_cell ]), class: "contents")
      end

      def hidden(text) = render(Community::AstryxComponentVisuallyHidden::Component.new) { text }

      # Poetry's ghost icon button, named by the value it copies; its icon
      # turns to a check for 1.5s after a copy, an x after a failed one.
      def copy_button(text)
        label = t("community.astryx_component_timestamp.copy_value", value: text, default: "Copy %{value}")
        attrs = Poetry::Core::HTML::Attributes.merged(
          stimulus_attributes_for(:copy),
          { "data-astryx-component-timestamp-copy" => "", "data-community--astryx-component-timestamp-text-param" => text,
            "data-community--astryx-component-timestamp-label-param" => label }
        ).symbolize_keys
        button = Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-sm", label:, class: css(:copy), **attrs)
        render(button) { safe_join(%i[copy check x].map { glyph(_1) }) }
      end

      def glyph(name)
        render(Poetry::Ui::Icon::Component.new(name:, class: css(:glyph), data: { astryx_component_timestamp_glyph: name }))
      end

      # --- the text ---

      # The Text item's span round the <time>, or round the link round it:
      # the component's root, with the host's attributes.
      def text_element(wiring = nil)
        attrs = root_attributes.except("data-component").merge("identity" => self.class.component_title).symbolize_keys
        attrs = Poetry::Core::HTML::Attributes.merged(attrs.stringify_keys, live_attributes).symbolize_keys if live_relative?
        text = TEXT.new(type:, size:, color:, weight:, **attrs)
        inner = linked? ? link(wiring) : time_element(wiring)
        render(text) { inner }
      end

      # The root's attributes: the format the text is written in.
      def root_attributes
        super("data-format" => effective_format.to_s)
      end

      def time_element(wiring)
        attrs = { "datetime" => instant.iso8601(3) }
        attrs["aria-label"] = relative_label if relative?
        if wiring
          attrs["tabindex"] = "0"
          attrs = Poetry::Core::HTML::Attributes.merged(attrs, flat(wiring))
        end
        attrs = Poetry::Core::HTML::Attributes.merged(attrs, stimulus_attributes_for(:time)) if live_relative?
        element_tag(:time, display_text, **attrs.symbolize_keys)
      end

      # The Link item round the <time>, in the surrounding colour, carrying
      # the card's wiring when there is a card.
      def link(wiring)
        attrs = wiring ? { id: wiring[:id], data: wiring[:data] } : {}
        words = time_element(nil)
        render(Community::AstryxComponentLink::Component.new(href:, target:, rel:, color: :inherit, type: :inherit, class: css(:link), **attrs)) { words }
      end

      # The composed trigger's wiring, flat.
      def flat(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{_1.to_s.tr("_", "-")}" }
        { "id" => wiring[:id] }.merge(data)
      end

      # The relative words, then the full date in the app's zone, its zone
      # spelled out.
      def relative_label
        date = write(:full, host_zone, long_zone: true)
        t("community.astryx_component_timestamp.relative_label", relative: display_text, date:, default: "%{relative}, %{date}")
      end

      # --- live ---

      def live_relative? = live && relative?

      def live_attributes = stimulus_attributes_for(:live)

      def iso_instant = instant.iso8601(3)

      def relative_style = effective_format == :relative_short ? "narrow" : "long"

      # auto stops at its threshold; relative never does.
      def live_threshold = time_format == :auto ? auto_threshold : 0

      def live_fallback = time_format == :auto ? write(:date_time, zone_for(display_zone_id), zone_shown: timezone_shown) : ""

      def live_label
        t("community.astryx_component_timestamp.relative_label", relative: "%{relative}", date: write(:full, host_zone, long_zone: true),
                                                                 default: "%{relative}, %{date}")
      end

      def copied_text = t("community.astryx_component_timestamp.copied", default: "Copied")

      def failed_text = t("community.astryx_component_timestamp.copy_failed", default: "Failed to copy value to clipboard.")
    end
  end
end

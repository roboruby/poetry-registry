# frozen_string_literal: true

module Community
  module ReactAriaCssDaterangepicker
    # A date range picker: two segmented date fields (start and end) in one
    # inset field with a chevron button that opens a range calendar in a
    # popover. Typing either date re-selects the calendar; picking a range
    # in the calendar fills both fields and closes the popover. Each field
    # posts its ISO date as name[start] and name[end], with or without JS.
    # granularity: :minute or :second adds the original's time segments to
    # both ends: each field is then Poetry's DateTimeField (ISO
    # yyyy-mm-ddThh:mm, :ss with seconds) and the calendar still picks the
    # days, keeping the times the fields hold. unavailable: names the days
    # the calendar refuses (the original's isDateUnavailable), and
    # contiguous: false lets a range run across them (its
    # allowsNonContiguousRanges).
    # The label, description and error are Poetry's field in React Aria's
    # form look (react-aria-css-form), the fields are Poetry's date fields in
    # react-aria-css-datefield's segments, and the popover and calendar wear
    # react-aria-css-popover and react-aria-css-rangecalendar.
    #
    # Adapted from React Aria's css-daterangepicker (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. The React version is
    # DateRangePicker, Group, two DateInputs, FieldButton, Popover and
    # RangeCalendar; this one composes Poetry's DateField (or
    # DateTimeField), Popover and Calendar under a small glue controller.
    #
    # @example A trip
    #   <%= react_aria_css_daterangepicker(label: "Trip dates", name: "trip",
    #         value: Date.new(2026, 11, 12)..Date.new(2026, 11, 19)) %>
    class Component < Poetry::Core::Component
      include Poetry::Ui::DateParsing

      helper :react_aria_css_daterangepicker

      AGENT_RULES = [
        "name: is the form base: the dates post as name[start] and name[end], ISO yyyy-mm-dd.",
        "value: preselects the range - Date..Date, [start, end] or { start:, end: }.",
        "Always pass label: (the visible field label); it names the group of two fields.",
        "Listen for community--react-aria-css-daterangepicker:change (detail.start, detail.end).",
        "granularity: :minute (or :second) adds time segments at both ends; each posts as yyyy-mm-ddThh:mm(:ss).",
        "unavailable: lists the days the calendar refuses (days, Ranges of days, weekday names); a pick that would " \
        "run across one starts a new range there unless contiguous: false. Typed dates are not checked: the model " \
        "validates."
      ].freeze

      # The original's granularity, down to the smallest unit each end
      # edits: the day alone, or the day and a time to the minute or second.
      GRANULARITIES = %i[day minute second].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-daterangepicker" do
            register
            action :picked, on: event(:calendar, :change)
            action :typed, on: event(:date_field, :change)
          end
        end
      end

      option :label, :string, doc: "The visible field label; it names the group of two date fields."
      option :name, :string, required: true, doc: "The form base: the dates post as name[start] and name[end]."
      option :value, ActiveModel::Type::Value.new,
             doc: "The preselected range: Date..Date, [start, end] or { start:, end: } (Times or ISO date-times " \
                  "with a time granularity)."
      option :granularity, :symbol, default: :day,
                                    doc: "The smallest unit each end edits: :day, or :minute or :second to add " \
                                         "time segments (Poetry's DateTimeField); the calendar still picks the days."
      option :min, ActiveModel::Type::Value.new, doc: "The earliest allowed date (Date or ISO string)."
      option :max, ActiveModel::Type::Value.new, doc: "The latest allowed date (Date or ISO string)."
      option :unavailable, ActiveModel::Type::Value.new,
             doc: "The days the calendar refuses, as Poetry's Calendar takes them: a list of days (a Date or ISO " \
                  "string), Ranges of days and weekday names (:saturday). They keep focus and the arrow keys, " \
                  "are struck through and cannot be picked; typed dates are not checked against the list."
      option :contiguous, :boolean, default: true,
                                    doc: "Whether a range must be free of unavailable days: a pick that would run " \
                                         "across one starts a new range at the picked day. false lets a range run " \
                                         "across them (the original's allowsNonContiguousRanges)."
      option :description, :string, doc: "Help text under the field (hidden while an error shows)."
      option :error_message, :string, doc: "An error under the field; marks both dates invalid."
      option :disabled, :boolean, default: false, doc: "Disables both fields and the button."
      option :open, :boolean, default: false, doc: "Server-renders the calendar popover open."

      validates :granularity, inclusion: { in: GRANULARITIES }

      part "react-aria-css-daterangepicker", "The root: the glue controller between the fields and the calendar"
      part "react-aria-css-daterangepicker-group", "The inset field: the two dates, the dash and the chevron button",
           states: { "data-invalid" => "error_message: is set", "data-disabled" => "disabled: is set" }
      part "react-aria-css-daterangepicker-fields", "The row holding the start date, the dash and the end date"

      private

      def base_id = @base_id ||= poetry_instance_id("react-aria-css-daterangepicker")
      def group_id = "#{base_id}-group"

      def range = @range ||= parse_range(value)
      def start_date = range[0]
      def end_date = range[1]
      def invalid? = error_message.present?

      # One end's segmented field: a DateField for the day alone, a
      # DateTimeField when the granularity reaches the time.
      def date_field(edge)
        if time?
          Poetry::Ui::DateTimeField::Component.new(**date_field_options(edge), seconds: granularity == :second)
        else
          Poetry::Ui::DateField::Component.new(**date_field_options(edge))
        end
      end

      def time? = granularity != :day

      def date_field_options(edge)
        { name: "#{name}[#{edge}]", id: "#{base_id}-#{edge}", value: edge_value(edge),
          label: t("community.react_aria_css_daterangepicker.#{edge}", default: edge == :start ? "Start date" : "End date"),
          min: bound(min), max: bound(max, last: true), disabled:, invalid: invalid? }.compact
      end

      # An end's value: its day, or with a time granularity the wall time
      # as given (a Time or DateTime keeps its own clock, an ISO string reads
      # as written, a bare day starts at midnight).
      def edge_value(edge)
        return edge == :start ? start_date : end_date unless time?

        wall_time(raw_range[edge == :start ? 0 : 1])
      end

      # A bound: a day, or with a time granularity a wall time (a latest
      # day, max:, runs to its last minute).
      def bound(given, last: false) = time? ? wall_time(given, last:) : to_date(given)

      def wall_time(given, last: false)
        return if given.blank?

        moment = case given
        when DateTime, Time, ActiveSupport::TimeWithZone then given
        when Date then last ? given.end_of_day : given.beginning_of_day
        else DateTime.parse(given.to_s)
        end
        moment.strftime(granularity == :second ? "%FT%T" : "%FT%H:%M")
      rescue Date::Error
        nil
      end

      # The range's two ends as given, in the shapes value: takes.
      def raw_range
        case value
        when Range then [ value.begin, value.end ]
        when Array then [ value[0], value[1] ]
        when Hash then value.symbolize_keys.values_at(:start, :end)
        else [ value, nil ]
        end
      end

      def group_attributes(field)
        attrs = field.control_attributes.except("aria-invalid")
          .merge("role" => "group", "data-slot" => "react-aria-css-daterangepicker-group", "class" => css(:group))
        attrs["data-invalid"] = "" if invalid?
        attrs["data-disabled"] = "" if disabled
        attrs
      end

      # The original's popover opens at the field's start (bottom start).
      def popover_options
        { label: label.presence || t("community.react_aria_css_daterangepicker.calendar", default: "Choose dates"),
          open:, side: :bottom, align: :start, class: css(:control),
          content_class: "react-aria-css-popover react-aria-css-button react-aria-css-calendar react-aria-css-rangecalendar #{css(:popover)}",
          key: "#{base_id}-popover" }
      end

      # Popover hands a composed trigger its wiring. This keeps the wiring
      # and draws nothing in the trigger's own place, after the anchor, so
      # the button can be drawn inside the group, in the field's row, as
      # the original's FieldButton is. The empty string matters: a block
      # that answers nil gets Popover's default button.
      def hold_trigger(wiring)
        @trigger_wiring = wiring
        "".html_safe
      end

      # The FieldButton: a small secondary button whose tinted face (the
      # primary mixed into the background) is the item's css. The original
      # names it by itself and the field's label: "Calendar Trip dates". It
      # carries the wiring hold_trigger kept, so the template sets the
      # trigger before the anchor that renders it.
      def trigger_options
        { variant: :secondary, size: :"icon-xs", disabled:, class: css(:button),
          label: [ t("community.react_aria_css_daterangepicker.open", default: "Calendar"), label.presence ].compact.join(" "),
          **@trigger_wiring }
      end

      # The original's range calendar: the month title a level-two heading,
      # only the weeks the month needs, one-letter weekdays, and the
      # neighbouring months' days disabled. Its range description's id
      # derives from the key, so it follows this picker's own. The
      # unavailable days and whether a range may run across them go to it as
      # given.
      def calendar_options
        { mode: :range, selected: [ start_date, end_date ].compact.presence, month: start_date,
          min: to_date(min), max: to_date(max), unavailable: unavailable.presence, contiguous:,
          key: "#{base_id}-calendar",
          heading_level: :h2, fixed_weeks: false, weekday_format: :narrow, outside_days: :disabled }.compact
      end

      private :base_id, :group_id, :range, :start_date, :end_date, :invalid?, :date_field, :time?,
              :date_field_options, :edge_value, :bound, :wall_time, :raw_range,
              :group_attributes, :popover_options, :hold_trigger, :trigger_options, :calendar_options
    end
  end
end

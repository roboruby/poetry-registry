# frozen_string_literal: true

require "date"

module Community
  module ReactAriaCssDatepicker
    # A date picker after React Aria's: a label, a segmented date field
    # with a chevron button inside its right edge, an optional description
    # and error, and a calendar in a popover anchored to the field. Typing
    # in the segments re-selects the calendar; picking a day fills the
    # segments and closes the popover. The date field is the form value
    # (ISO yyyy-mm-dd, with or without JS). granularity: :minute or
    # :second adds the original's time segments: the field is then Poetry's
    # DateTimeField (ISO yyyy-mm-ddThh:mm, :ss with seconds) and the
    # calendar still picks the day, keeping the time the field holds.
    # unavailable: names the days the calendar refuses (the original's
    # isDateUnavailable): they keep focus and the arrow keys, are struck
    # through and cannot be picked.
    #
    # Composes Poetry's Field, DateField (or DateTimeField), Popover,
    # Button and Calendar, dressed by the merged react-aria-css-form,
    # -datefield, -popover, -calendar and -button restyles.
    #
    # Adapted from React Aria/css-datepicker (Apache-2.0, Adobe),
    # https://github.com/adobe/react-spectrum.
    #
    # @example
    #   <%= react_aria_css_datepicker(name: "event[date]", label: "Event date",
    #                                 value: Date.new(2026, 11, 12), description: "When it starts.") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_datepicker

      AGENT_RULES = [
        "name: is required; the date posts as ISO yyyy-mm-dd through the date field's native input.",
        "granularity: :minute (or :second) adds time segments; the value then posts as yyyy-mm-ddThh:mm(:ss).",
        "error_message: shows the error line and marks the field invalid; invalid: marks it without a line.",
        "unavailable: lists the days the calendar refuses (days, Ranges of days, weekday names); a typed date is " \
        "not checked against it, so the model validates."
      ].freeze

      # The original's granularity, down to the smallest unit the field
      # edits: the day alone, or the day and a time to the minute or second.
      GRANULARITIES = %i[day minute second].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-datepicker" do
            register
            action :typed, on: event(:date_field, :change)
            action :picked, on: event(:calendar, :change)
          end
        end
      end

      option :name, :string, required: true, doc: "The form field name; the date posts as ISO yyyy-mm-dd."
      option :value, ActiveModel::Type::Value.new,
             doc: "The chosen date, a Date or ISO string (a Time or ISO date-time with a time granularity); nil " \
                  "renders empty."
      option :granularity, :symbol, default: :day,
                                    doc: "The smallest unit the field edits: :day, or :minute or :second to add " \
                                         "time segments (Poetry's DateTimeField); the calendar still picks the day."
      option :label, :string, doc: "The visible label above the field."
      option :description, :string, doc: "Help text under the field, hidden while it is invalid."
      option :error_message, :string, doc: "The error line; its presence marks the field invalid."
      option :invalid, :boolean, default: false, doc: "Marks the field invalid without an error line."
      option :min, ActiveModel::Type::Value.new, doc: "The earliest selectable date (Date or ISO string)."
      option :max, ActiveModel::Type::Value.new, doc: "The latest selectable date (Date or ISO string)."
      option :unavailable, ActiveModel::Type::Value.new,
             doc: "The days the calendar refuses, as Poetry's Calendar takes them: a list of days (a Date or ISO " \
                  "string), Ranges of days and weekday names (:saturday). They keep focus and the arrow keys, " \
                  "are struck through and cannot be picked; a typed date is not checked against the list."
      option :month, ActiveModel::Type::Value.new, doc: "The month the calendar opens on when no value is set."
      option :required, :boolean, default: false, doc: "Marks the date required."
      option :disabled, :boolean, default: false, doc: "Disables the field and its button."
      option :input_id, :string, doc: "The native input's DOM id; derived from name: when absent."

      validates :granularity, inclusion: { in: GRANULARITIES }

      part "react-aria-css-datepicker", "The root: the label, the field row, the description and the error"

      private

      # The segmented field: a DateField for the day alone, a DateTimeField
      # when the granularity reaches the time.
      def date_field
        if time?
          Poetry::Ui::DateTimeField::Component.new(**date_field_options, seconds: granularity == :second)
        else
          Poetry::Ui::DateField::Component.new(**date_field_options)
        end
      end

      def time? = granularity != :day

      def field
        @field ||= Poetry::Ui::Field::Component.new(
          id: control_id, label_text: label.presence, hint: description.presence,
          error: error_message.presence, invalid: invalid, required: required
        )
      end

      def control_id
        input_id.presence || "#{name.to_s.gsub(/[^A-Za-z0-9]+/, '_').delete_suffix('_')}_date"
      end

      def date_field_options
        describedby = field.control_attributes["aria-describedby"]
        { name: name, value: field_value(value), id: control_id, min: field_value(min), max: field_value(max, last: true),
          required: required, disabled: disabled, invalid: invalid || error_message.present?,
          described_by: describedby, label: (label.presence ? nil : t_choose) }.compact
      end

      # What the field holds: the day, or with a time granularity the wall
      # time as given (a Time or DateTime keeps its own clock, an ISO string
      # reads as written, a bare day starts at midnight; a latest day, max:,
      # runs to its last minute).
      def field_value(given, last: false)
        return parsed(given) unless time?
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

      # The field row (the popover's root, holding the date field and the
      # button) is a group named by the label, as the original's is.
      def popover_options
        { align: :start, label: label.presence || t_choose, key: "#{control_id}-calendar",
          role: "group", "aria-label": label.presence,
          content_class: "react-aria-css-popover react-aria-css-calendar react-aria-css-button " \
                         "react-aria-css-datepicker-panel w-auto" }.compact
      end

      # The button is named after its field, as the original's is
      # ("Calendar Event date").
      def trigger_options
        { variant: :ghost, size: :"icon-xs", label: [ t_calendar, label.presence ].compact.join(" "), disabled: disabled }
      end

      # The original's calendar: the month title a level-two heading, only
      # the weeks the month needs, one-letter weekdays, and the neighbouring
      # months' days disabled. The unavailable days go to it as given.
      def calendar_options
        { selected: parsed(value), month: parsed(value) || parsed(month), min: parsed(min), max: parsed(max),
          unavailable: unavailable.presence,
          heading_level: :h2, fixed_weeks: false, weekday_format: :narrow, outside_days: :disabled }.compact
      end

      def t_choose = t("community.react_aria_css_datepicker.choose", default: "Choose date")
      def t_calendar = t("community.react_aria_css_datepicker.calendar", default: "Calendar")

      # A value's day: a Date as it is, a Time or DateTime by its own clock,
      # an ISO date or date-time string by its date.
      def parsed(date)
        return date if date.nil? || date.instance_of?(Date)
        return date.to_date if date.respond_to?(:strftime)

        Date.iso8601(date.to_s)
      rescue Date::Error
        nil
      end
    end
  end
end

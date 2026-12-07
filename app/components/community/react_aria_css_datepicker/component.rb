# frozen_string_literal: true

require "date"

module Community
  module ReactAriaCssDatepicker
    # A date picker after React Aria's: a label, a segmented date field
    # with a chevron button inside its right edge, an optional description
    # and error, and a calendar in a popover anchored to the field. Typing
    # in the segments re-selects the calendar; picking a day fills the
    # segments and closes the popover. The date field is the form value
    # (ISO yyyy-mm-dd, with or without JS).
    #
    # Composes Poetry's Field, DateField, Popover, Button and Calendar,
    # dressed by the merged react-aria-css-form, -datefield, -popover,
    # -calendar and -button restyles.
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
        "error_message: shows the error line and marks the field invalid; invalid: marks it without a line."
      ].freeze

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
      option :value, ActiveModel::Type::Value.new, doc: "The chosen date, a Date or ISO string; nil renders empty."
      option :label, :string, doc: "The visible label above the field."
      option :description, :string, doc: "Help text under the field, hidden while it is invalid."
      option :error_message, :string, doc: "The error line; its presence marks the field invalid."
      option :invalid, :boolean, default: false, doc: "Marks the field invalid without an error line."
      option :min, ActiveModel::Type::Value.new, doc: "The earliest selectable date (Date or ISO string)."
      option :max, ActiveModel::Type::Value.new, doc: "The latest selectable date (Date or ISO string)."
      option :month, ActiveModel::Type::Value.new, doc: "The month the calendar opens on when no value is set."
      option :required, :boolean, default: false, doc: "Marks the date required."
      option :disabled, :boolean, default: false, doc: "Disables the field and its button."
      option :input_id, :string, doc: "The native input's DOM id; derived from name: when absent."

      part "react-aria-css-datepicker", "The root: the label, the field row, the description and the error"

      private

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
        { name: name, value: parsed(value), id: control_id, min: parsed(min), max: parsed(max),
          required: required, disabled: disabled, invalid: invalid || error_message.present?,
          described_by: describedby, label: (label.presence ? nil : t_choose) }.compact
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
      # months' days disabled.
      def calendar_options
        { selected: parsed(value), month: parsed(value) || parsed(month), min: parsed(min), max: parsed(max),
          heading_level: :h2, fixed_weeks: false, weekday_format: :narrow, outside_days: :disabled }.compact
      end

      def t_choose = t("community.react_aria_css_datepicker.choose", default: "Choose date")
      def t_calendar = t("community.react_aria_css_datepicker.calendar", default: "Calendar")

      def parsed(date)
        return date if date.is_a?(Date) || date.nil?

        Date.iso8601(date.to_s)
      rescue Date::Error
        nil
      end
    end
  end
end

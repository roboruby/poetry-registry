# frozen_string_literal: true

module Community
  module ReactAriaCssDaterangepicker
    # A date range picker: two segmented date fields (start and end) in one
    # inset field with a chevron button that opens a range calendar in a
    # popover. Typing either date re-selects the calendar; picking a range
    # in the calendar fills both fields and closes the popover. Each field
    # posts its ISO date as name[start] and name[end], with or without JS.
    # The label, description and error are Poetry's field in React Aria's
    # form look (react-aria-css-form), the fields are Poetry's date fields in
    # react-aria-css-datefield's segments, and the popover and calendar wear
    # react-aria-css-popover and react-aria-css-rangecalendar.
    #
    # Adapted from React Aria's css-daterangepicker (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. The React version is
    # DateRangePicker, Group, two DateInputs, FieldButton, Popover and
    # RangeCalendar; this one composes Poetry's DateField, Popover and
    # Calendar under a small glue controller.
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
        "Listen for community--react-aria-css-daterangepicker:change (detail.start, detail.end)."
      ].freeze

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
      option :value, ActiveModel::Type::Value.new, doc: "The preselected range: Date..Date, [start, end] or { start:, end: }."
      option :min, ActiveModel::Type::Value.new, doc: "The earliest allowed date (Date or ISO string)."
      option :max, ActiveModel::Type::Value.new, doc: "The latest allowed date (Date or ISO string)."
      option :description, :string, doc: "Help text under the field (hidden while an error shows)."
      option :error_message, :string, doc: "An error under the field; marks both dates invalid."
      option :disabled, :boolean, default: false, doc: "Disables both fields and the button."
      option :open, :boolean, default: false, doc: "Server-renders the calendar popover open."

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

      def date_field_options(edge)
        { name: "#{name}[#{edge}]", id: "#{base_id}-#{edge}", value: edge == :start ? start_date : end_date,
          label: t("community.react_aria_css_daterangepicker.#{edge}", default: edge == :start ? "Start date" : "End date"),
          min: to_date(min), max: to_date(max), disabled:, invalid: invalid? }.compact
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

      # The FieldButton: a small secondary button whose tinted face (the
      # primary mixed into the background) is the item's css. The original
      # names it by itself and the field's label: "Calendar Trip dates".
      def trigger_options
        { variant: :secondary, size: :"icon-xs", disabled:, class: css(:button),
          label: [ t("community.react_aria_css_daterangepicker.open", default: "Calendar"), label.presence ].compact.join(" ") }
      end

      # The original's range calendar: the month title a level-two heading,
      # only the weeks the month needs, one-letter weekdays, and the
      # neighbouring months' days disabled. Its range description's id
      # derives from the key, so it follows this picker's own.
      def calendar_options
        { mode: :range, selected: [ start_date, end_date ].compact.presence, month: start_date,
          min: to_date(min), max: to_date(max), key: "#{base_id}-calendar",
          heading_level: :h2, fixed_weeks: false, weekday_format: :narrow, outside_days: :disabled }.compact
      end

      private :base_id, :group_id, :range, :start_date, :end_date, :invalid?, :date_field_options,
              :group_attributes, :popover_options, :trigger_options, :calendar_options
    end
  end
end

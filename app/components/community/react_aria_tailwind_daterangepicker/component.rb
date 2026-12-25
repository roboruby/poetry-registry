# frozen_string_literal: true

module Community
  module ReactAriaTailwindDaterangepicker
    # A date range picker in React Aria's Tailwind look: two segmented date
    # fields (start and end) with a dash between them in one 36px rounded
    # field, and a calendar button that opens a range calendar in a popover.
    # Typing a complete pair re-selects the calendar; picking a range in the
    # calendar fills both fields and closes the popover. Each field posts its
    # ISO date as name[start] and name[end], with or without JS.
    #
    # The behaviour is react-aria-css-daterangepicker's controller, reused
    # through the same wiring; the look composes react-aria-tailwind-field
    # (label, description, error), react-aria-tailwind-datefield (segments),
    # react-aria-tailwind-popover and react-aria-tailwind-rangecalendar.
    #
    # Adapted from React Aria's tailwind-daterangepicker (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. The React version is
    # DateRangePicker, FieldGroup, two DateInputs, FieldButton, Popover and
    # RangeCalendar; this one composes Poetry's Field, DateField, Popover and
    # Calendar.
    #
    # @example A trip
    #   <%= react_aria_tailwind_daterangepicker(label: "Trip dates", name: "trip",
    #         value: Date.new(2026, 11, 12)..Date.new(2026, 11, 19)) %>
    class Component < Poetry::Core::Component
      include Poetry::Ui::DateParsing

      helper :react_aria_tailwind_daterangepicker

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
      option :disabled, :boolean, default: false, doc: "Disables both fields and the calendar button."
      option :open, :boolean, default: false, doc: "Server-renders the calendar popover open."

      part "react-aria-tailwind-daterangepicker", "The root: wires the fields to the calendar"
      part "react-aria-tailwind-daterangepicker-group", "The field: the two dates, the dash and the calendar button",
           states: { "data-invalid" => "error_message: is set", "data-disabled" => "disabled: is set" }
      part "react-aria-tailwind-daterangepicker-fields", "The scrolling row holding the start date, the dash and the end date"
      part "react-aria-tailwind-daterangepicker-dash", "The dash between the two dates"

      private

      def base_id = @base_id ||= poetry_instance_id("react-aria-tailwind-daterangepicker")
      def group_id = "#{base_id}-group"

      def range = @range ||= parse_range(value)
      def start_date = range[0]
      def end_date = range[1]
      def invalid? = error_message.present?

      def date_field_options(edge)
        { name: "#{name}[#{edge}]", id: "#{base_id}-#{edge}", value: edge == :start ? start_date : end_date,
          label: t("community.react_aria_tailwind_daterangepicker.#{edge}", default: edge == :start ? "Start date" : "End date"),
          min: to_date(min), max: to_date(max), disabled:, invalid: invalid? }.compact
      end

      def group_attributes(field)
        attrs = field.control_attributes.except("aria-invalid")
          .merge("role" => "group", "data-slot" => "react-aria-tailwind-daterangepicker-group", "class" => css(:group))
        attrs["data-invalid"] = "" if invalid?
        attrs["data-disabled"] = "" if disabled
        attrs
      end

      def popover_options
        { label: label.presence || t("community.react_aria_tailwind_daterangepicker.calendar", default: "Choose dates"),
          open:, side: :bottom, align: :start, class: css(:control),
          content_class: "react-aria-tailwind-popover react-aria-tailwind-button react-aria-tailwind-calendar " \
                         "react-aria-tailwind-rangecalendar #{css(:popover)}",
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

      # The original names the button by itself and the field's label:
      # "Calendar Trip dates". It carries the wiring hold_trigger kept, so
      # the template sets the trigger before the anchor that renders it.
      def trigger_options
        { variant: :ghost, size: :"icon-xs", disabled:, class: css(:button),
          label: [ t("community.react_aria_tailwind_daterangepicker.open", default: "Calendar"), label.presence ].compact.join(" "),
          **@trigger_wiring }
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
              :group_attributes, :popover_options, :hold_trigger, :trigger_options, :calendar_options
    end
  end
end

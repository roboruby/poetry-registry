# frozen_string_literal: true

module Community
  module AstryxComponentDateTimeInput
    # A date and a time under one label: a row of two bordered boxes 8px
    # apart, the date box (a calendar button and a typed date, the
    # astryx-component-date-input item) and the time box (a clock glyph
    # and a typed time, the astryx-component-time-input item). Each grows
    # from a 196px basis, so the two sit side by side from 400px and wrap
    # onto their own rows below it.
    #
    # The value is a local wall time, "YYYY-MM-DDTHH:MM" (with ":SS" under
    # seconds:), posted under name: from one hidden field that stays empty
    # until both parts are set. A date that commits with no time takes the
    # browser's clock; on the day of min: or max: the time is pulled inside
    # the bound, and the time box refuses times beyond it. Clearing the
    # date clears the whole value; an emptied time keeps the one it had,
    # and a time typed before any date is dropped when the time box loses
    # focus. A rejected date or time shows its message under the row in
    # place of the host's status.
    #
    # The label names the date input; the time input is named
    # "<label> time" (time_label:), and the calendar "Choose date and
    # time". The description and the status describe both inputs.
    #
    # live_status: true is the field's status seam: the field renders its
    # message box for each status in a <template>, both boxes and the row
    # carry the field's edge (and the date box its glyph, attached or as a
    # tooltip), and a host's script sets or clears the status by writing
    # the field's status and message values. It meets a rejection as the
    # boxes' own seams do: a rejected date's or a refused time's message
    # takes the place of a warning, a success or an error with no message,
    # and a host's error with a message wins over either; both inputs'
    # aria-invalid and aria-describedby follow.
    #
    # Adapted from Astryx's DateTimeInput (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/DateTimeInput/DateTimeInput.tsx at v0.7.22 (the
    # fine-pointer typed surface), its English strings from
    # packages/core/locales/en.json.
    #
    # @example A meeting time with a clear button
    #   <%= astryx_component_date_time_input(id: "meeting", name: "meeting_at", label: "Meeting time",
    #                                        placeholder: "Select a date", clear: true) %>
    #
    # @example An appointment between two moments, in 24 hours
    #   <%= astryx_component_date_time_input(id: "appointment", name: "appointment_at", label: "Appointment",
    #                                        min: "2026-03-10T09:00", max: "2026-03-20T17:00", hour_format: :h24) %>
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_date_time_input(id: "kickoff", name: "kickoff_at", label: "Kickoff", live_status: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_date_time_input

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[detached attached tooltip].freeze
      HOUR_FORMATS = %i[h12 h24].freeze
      TIME_INCREMENTS = [ 1, 5, 10, 15, 30 ].freeze
      ENTRY_ERROR_BEHAVIORS = %i[complete blur_or_enter].freeze
      IDENTIFIER = "community--astryx-component-date-time-input"
      FIELD = Community::AstryxComponentField::Component::CONTROLLER
      # A date, then optionally a time: "2026-03-21", "2026-03-21T14:30", "2026-03-21T14:30:45".
      ISO = /\A\s*(\d{4}-\d{2}-\d{2})(?:[T ](\d{1,2}):(\d{2})(?::(\d{2})(?:\.\d+)?)?)?\s*\z/

      # The original's English, the default of each lookup.
      ENGLISH = { time_label: "%{label} time", calendar_label: "Choose date and time" }.freeze

      AGENT_RULES = [
        "value:, min: and max: are ISO date-times (\"2026-03-21T14:30\") or Time objects; name: posts the local wall time " \
        "from one hidden field, empty until both the date and the time are set.",
        "Listen for community--astryx-component-date-time-input:change (detail { value }, the date-time or null).",
        "hour_format: is :h12 or :h24; leave it unset so the time follows the locale's clock."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER, if: :controlled? do
            register
            value :min, from: :iso_min
            value :max, from: :iso_max
            value :seconds
            value :caller_message, from: :caller_message?
            value :live, from: :live_status
            action :dated, on: "community--astryx-component-date-input:change"
            action :rejected, on: "community--astryx-component-date-input:entry-error"
            action :timed, on: "community--astryx-component-time-input:change"
            action :refused, on: "community--astryx-component-time-input:entry-error"
            action :left, on: :focusout
            action :morphed, on: "turbo:morph-element"
          end
          controller(FIELD) { target :edge, if: :live_status }
        end
        on :value do
          controller(IDENTIFIER, if: :controlled?) { target :value }
        end
      end

      option :id, :string, doc: "The date input's DOM id: the label's for, and the start of every other id the field renders."
      option :label, :string, required: true, doc: "The field's label, which names the date input."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the row."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on both inputs."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :name, :string, doc: "The form param the date-time posts under, from one hidden field; empty until both parts are set."
      option :value, ActiveModel::Type::Value.new,
                     doc: "The date-time: an ISO string (\"2026-03-21T14:30\", or with seconds) or a Time, read as wall time."
      option :placeholder, :string, doc: "What the empty date box shows (\"Select a date\")."
      option :time_placeholder, :string, doc: "What the empty time box shows (\"Select a time\")."
      option :time_label, :string, doc: "The time input's accessible name (\"<label> time\")."
      option :date_format, :symbol, default: :date_long,
                                    doc: "How the date box writes the date: date_long (March 21, 2026), date (Mar 21, 2026), " \
                                         "date_weekday (Sat, Mar 21, 2026) or system_date (2026-03-21)."
      option :hour_format, :symbol, doc: "h12 (\"2:30 PM\") or h24 (\"14:30\"); unset, the locale's clock."
      option :seconds, :boolean, default: false, doc: "Reads, writes and posts seconds in the time."
      option :time_increment, :integer, default: 1, doc: "The minutes ArrowUp and ArrowDown step the time by: 1, 5, 10, 15 or 30."
      option :min, ActiveModel::Type::Value.new,
                   doc: "The earliest date-time: its date bounds the calendar and the typed date, its time the time on that day."
      option :max, ActiveModel::Type::Value.new,
                   doc: "The latest date-time: its date bounds the calendar and the typed date, its time the time on that day."
      option :today, ActiveModel::Type::Value.new,
                     doc: "The day the calendar rings as today and opens on without a value (Date.current by default)."
      option :week_start, :integer, default: 0, doc: "The calendar's first weekday column, 0 for Sunday to 6 for Saturday."
      option :entry_error_behavior, :symbol,
                                    doc: "complete shows a refused date or time as soon as it is whole; blur_or_enter waits for " \
                                         "Enter or blur. Unset, the form layout's default, else complete."
      option :clear, :boolean, default: false, doc: "Shows a clear button in the date box while a value is set."
      option :size, :symbol, default: :md, doc: "Both boxes' height: sm 28px, md 32px, lg 36px."
      option :disabled, :boolean, default: false,
                                  doc: "Dims both boxes, which keep their tab stops (aria-disabled, read only) and take nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the hovered or focused box, and both inputs' description."
      option :loading, :boolean, default: false, doc: "Shows a spinner in the date box, dims both boxes and holds typing and picking."
      option :status, :symbol, doc: "error, warning or success: both boxes' edge and the status message's tint."
      option :status_message, :string, doc: "The status's message, under the row."
      option :status_variant, :symbol, default: :detached,
                                       doc: "detached (the original's) floats the message under the row; attached tucks it under " \
                                            "the row with the glyph in the date box; tooltip shows only that glyph, a button."
      option :live_status, :boolean, default: false,
                                     doc: "The status can change in the browser: a host's script writes the field's status and " \
                                          "message values (astryx-component-field's live_status:), and both boxes follow."

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :hour_format, inclusion: { in: HOUR_FORMATS }, allow_nil: true
      validates :time_increment, inclusion: { in: TIME_INCREMENTS }
      validates :entry_error_behavior, inclusion: { in: ENTRY_ERROR_BEHAVIORS }, allow_nil: true
      validate :date_times_read

      part "astryx-component-date-time-input", "The control: the row, the two names and the hidden value, inside the field",
           states: {
             "data-size" => { condition: "always - both boxes' height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-status-variant" => { condition: "always - where the status shows", values: STATUS_VARIANTS.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-loading" => "set when loading: is",
             "data-entry-error" => "a rejected date or time shows its message (the controller sets it)"
           }
      part "astryx-component-date-time-input-row", "The wrapping row of the date box and the time box, 8px apart"
      part "astryx-component-date-time-input-name", "The hidden text that names the date input"
      part "astryx-component-date-time-input-time-name", "The hidden text that names the time input"
      part "astryx-component-date-time-input-value", "The hidden field posting the date-time under name:"
      part "astryx-component-date-time-input-entry-message", "With the tooltip variant, a rejection's message for assistive technology only"

      # The field round the control and the status a rejection shows.
      # @api private
      def call
        render(field) { safe_join([ control, entry_status ]) }
      end

      # The control's attributes: its size, status and states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s, "data-status-variant" => status_variant.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-loading"] = "" if loading
        super(attrs.compact)
      end

      # The date input's id, which the label points at.
      def input_id = @input_id ||= id.presence || poetry_instance_id("astryx-component-date-time-input")

      # The time input's id.
      def time_id = "#{input_id}-time"

      # The posted value: "YYYY-MM-DDTHH:MM" (":SS" with seconds:), or "" until both parts are set.
      def iso_value = date_part && time_part ? "#{date_part}T#{time_part}" : ""

      # The earliest date-time, ISO, for the controller.
      # @api private
      def iso_min = join(*parts(min))

      # The latest date-time, ISO, for the controller.
      # @api private
      def iso_max = join(*parts(max))

      # Whether the host's error has a message, which a refused time does not replace.
      # @api private
      def caller_message? = status&.to_sym == :error && status_message.present?

      # Whether the field takes no typing or picking: disabled or busy.
      # @api private
      def inert? = disabled || loading

      # Whether the field carries its controller: while it takes typing, and
      # on the seam, whose status changes even while it does not.
      # @api private
      def controlled? = !inert? || live_status

      private

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: input_id, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant:, live_status:
        )
      end

      def control
        element_tag(:div, safe_join([ row, names, value_field ].compact), **root_attributes)
      end

      def row
        element_tag(:div, safe_join([ date_input, time_input ]), **element_attributes(:row))
      end

      # The date box alone, named by the hidden copy of the label; the
      # status glyph follows the field's variant.
      def date_input
        render(Community::AstryxComponentDateInput::Component.new(
                 id: input_id, label:, labelled_by: "#{input_id}-name", described_by: described_ids, calendar_label:,
                 value: date_part, placeholder:, date_format:, min: parts(min).first, max: parts(max).first, today:, week_start:,
                 entry_error_behavior:, clear:, size:, disabled:, disabled_message:, loading:, required:, optional:, status:,
                 status_message:, status_variant:, live_status:
               ))
      end

      # The calendar dialog's name: it sets the date of a date and time.
      def calendar_label = t("community.astryx_component_date_time_input.calendar_label", default: ENGLISH.fetch(:calendar_label))

      # The time box alone, named "<label> time", described as the field
      # describes the date; busy, it is held as a disabled one.
      def time_input
        render(Community::AstryxComponentTimeInput::Component.new(
                 id: time_id, label: time_name, labelled_by: "#{input_id}-time-name", described_by: described_ids,
                 value: time_part, placeholder: time_placeholder, hour_format:, seconds:, increment: time_increment,
                 min: bound_time(min), max: bound_time(max), entry_error_behavior:, size:, disabled: inert?,
                 disabled_message: (disabled_message if disabled), required:, optional:, status:, status_variant: :detached,
                 live_status:
               ))
      end

      def names
        safe_join([
          element_tag(:span, label, **element_attributes(:name, { "id" => "#{input_id}-name", "hidden" => true })),
          element_tag(:span, time_name, **element_attributes(:time_name, { "id" => "#{input_id}-time-name", "hidden" => true }))
        ])
      end

      def time_name = time_label.presence || t("community.astryx_component_date_time_input.time_label",
                                                default: ENGLISH.fetch(:time_label), label:)

      # The description and the host's status message, by id.
      def described_ids
        [ (field.description_id if description.present?), (field.status_id if status.present? && status_message.present?) ]
          .compact.join(" ").presence
      end

      def value_field
        return if name.blank?

        element_tag(:input, **element_attributes(:value, { "type" => "hidden", "name" => name, "value" => iso_value }))
      end

      # The status a rejected date or time shows under the row in place of
      # the host's, hidden until the controller writes a message into it;
      # with the tooltip variant, a message for assistive technology only.
      def entry_status
        return if inert?

        attrs = { "id" => "#{input_id}-entry-status", "hidden" => true }
        if status_variant.to_sym == :tooltip
          return element_tag(:span, "", **element_attributes(:entry_message, attrs))
        end

        render(Community::AstryxComponentFieldStatus::Component.new(
                 type: "error", message: " ", variant: status_variant.to_s,
                 **attrs.merge("data-astryx-component-date-time-input-entry" => "").symbolize_keys
               ))
      end

      def date_part = parts(value).first

      def time_part = parts(value).last

      # The time of a bound, on the day the value already has.
      def bound_time(bound)
        day, time = parts(bound)
        time if day && day == date_part
      end

      def join(day, time)
        return "" unless day

        time ? "#{day}T#{time}" : day
      end

      # A date-time as [ "YYYY-MM-DD", "HH:MM" ] (or "HH:MM:SS" with
      # seconds:), the time nil when it has none; [ nil, nil ] for none.
      def parts(raw)
        case raw
        when nil, "" then [ nil, nil ]
        when Time, DateTime, ActiveSupport::TimeWithZone then [ raw.strftime("%F"), raw.strftime(seconds ? "%T" : "%H:%M") ]
        when Date then [ raw.iso8601, nil ]
        else read(raw.to_s)
        end
      end

      def read(text)
        match = ISO.match(text) or return [ nil, nil ]
        day = Date.iso8601(match[1]).iso8601
        return [ day, nil ] unless match[2]

        hour, minute, second = match.captures.drop(1).map { it&.to_i }
        return [ nil, nil ] unless hour.between?(0, 23) && minute.between?(0, 59) && (second || 0).between?(0, 59)

        clock = [ hour, minute ]
        clock << (second || 0) if seconds
        [ day, clock.map { it.to_s.rjust(2, "0") }.join(":") ]
      rescue Date::Error
        [ nil, nil ]
      end

      def date_times_read
        { value:, min:, max: }.each do |key, raw|
          next if raw.blank? || raw.is_a?(Date) || raw.is_a?(Time) || raw.is_a?(ActiveSupport::TimeWithZone)

          errors.add(key, "is not an ISO date-time (\"2026-03-21T14:30\"): #{raw.inspect}") if parts(raw).first.nil?
        end
      end
    end
  end
end

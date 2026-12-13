# frozen_string_literal: true

module Community
  module AstryxComponentDateInput
    # A date field a person types into or picks from a calendar: a text
    # input with a calendar button at its start, and Poetry's calendar in a
    # popover under it, start-aligned. The value is an ISO date
    # (yyyy-mm-dd); the field shows it in date_format: ("March 21, 2026"
    # by default) and name: posts it from a hidden field.
    #
    # Typing reads English dates as the original's Gregorian reader does
    # (mar 21 2026, 3/21/2026, 21 March 2026, 2026-03-21, a day and month
    # without a year in the current year): a complete date is reported as
    # it is typed and the open calendar turns to it; Enter or leaving the
    # field commits the text, writing it in the field's format, or keeps
    # it with the reason it cannot be a date ("Invalid date", "Enter a
    # real date", or the min: and max: bounds). A press in the input,
    # ArrowDown and the calendar button open the calendar (only the button
    # moves focus into it); picking a day commits it, closes the calendar
    # and gives focus back to the input. clear: adds a clear button at the
    # box's end while a date is set.
    #
    # The label, description, marks, label tooltip and status are the
    # astryx-component-field item's. labelled_by: renders the control
    # alone, named by another element, with no field round it and no
    # message of its own: described_by: adds the ids that describe it,
    # and its entry-error event carries a rejection to the host.
    #
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s (the box's glyph for each
    # status), and a host's script sets or clears the status by writing the
    # field's status and message values. The seam meets a rejection as the
    # original's entry-error report does for a caller that hears its
    # rejections (onEntryErrorChange, which a host writing the status is):
    # the rejection's own message takes the place of a warning, a success
    # or an error with no message, a host's error with a message wins over
    # it, and when either ends the other shows. Without the seam a
    # rejection always shows its own message, as the original's does for a
    # caller that hears none. This box's controller keeps the input's
    # aria-invalid and aria-describedby for both. With labelled_by:,
    # live_status: says the field that composes the box is live: the box
    # carries the edge, the glyph and its templates for that field's
    # controller, and reads its status.
    #
    # Adapted from Astryx's DateInput (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/DateInput/DateInput.tsx and useTypedDate.ts at
    # v0.7.22, the typed-date reading from utils/calendarDateParser.ts and
    # utils/dateParser.ts, the field surface from
    # Field/inputStyles.stylex.ts and Field/InputClearButton.tsx, the
    # status glyph from hooks/useInputStatusIcon.tsx and the placement
    # from Popover/usePopover.tsx.
    #
    # @example A start date with a clear button
    #   <%= astryx_component_date_input(id: "start", name: "start_on", label: "Start date", placeholder: "Select a date", clear: true) %>
    #
    # @example A booking window, shown with the short month
    #   <%= astryx_component_date_input(id: "booking", name: "booked_on", label: "Booking date", value: Date.new(2026, 3, 12),
    #                                   min: "2026-03-08", max: "2026-03-21", date_format: :date) %>
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_date_input(id: "due", name: "due_on", label: "Due date", live_status: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_date_input

      SIZES = %i[sm md lg].freeze
      DATE_FORMATS = %i[date date_long date_weekday system_date].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      ENTRY_ERROR_BEHAVIORS = %i[complete blur_or_enter].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      STRFTIME = { date: "%b %-d, %Y", date_long: "%B %-d, %Y", date_weekday: "%a, %b %-d, %Y", system_date: "%Y-%m-%d" }.freeze
      IDENTIFIER = "community--astryx-component-date-input"
      FIELD = Community::AstryxComponentField::Component::CONTROLLER
      # The tooltip's focus and blur actions, as they read on the box.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze
      private_constant :FOCUS_ACTIONS

      # The original's English, the default of each lookup.
      ENGLISH = {
        placeholder: "Select a date", dialog: "Choose date", open: "Open calendar", close: "Close calendar",
        clear: "Clear %{label}", clear_tip: "Clear", invalid: "Invalid date", nonexistent: "Enter a real date",
        range_both: "Enter a date from %{min} to %{max}", range_min: "Enter a date on or after %{min}",
        range_max: "Enter a date on or before %{max}", range_other: "Enter an available date",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "value:, min: and max: are ISO dates (yyyy-mm-dd) or Date objects; name: posts the ISO date from a hidden field.",
        "Listen for community--astryx-component-date-input:change (detail { value }, an ISO date or null) to act on a date.",
        "date_format: is :date_long (the default), :date, :date_weekday or :system_date; never pass format:.",
        "Inside another control, render it alone with labelled_by: the id of the element that names it; described_by: adds " \
        "the ids that describe it, and community--astryx-component-date-input:entry-error (detail { error }) carries a rejection."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER, unless: :inert? do
            register
            value :value, from: :iso_value
            value :date_format, from: :format_name
            value :min, from: :min_iso
            value :max, from: :max_iso
            value :month, from: :month_key
            value :entry_error_behavior, from: :behavior_name
            value :messages
            value :live, from: :live_status
            action :opened, on: "poetry:popover:open"
            action :closed, on: "poetry:popover:closed"
            action :morphed, on: "turbo:morph-element"
          end
          controller(FIELD) { target :edge, if: :live_status }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on :box do
          controller(:popper) { target :anchor }
          controller IDENTIFIER, unless: :inert? do
            target :box
            action :leave, on: :focusout
          end
        end
        on :toggle do
          controller(IDENTIFIER, unless: :inert?) { target :toggle }
        end
        on :input do
          controller IDENTIFIER, unless: :inert? do
            target :input
            action :typed, on: :input
            action :keydown, on: :keydown
            action :press, on: :click
            action :blurred, on: :blur
          end
        end
        on :clear do
          controller IDENTIFIER, unless: :inert? do
            target :clear
            action :clear, on: :click
          end
        end
        on :value do
          controller(IDENTIFIER, unless: :inert?) { target :value }
        end
        on :alert do
          controller(IDENTIFIER, unless: :inert?) { target :alert }
        end
      end

      option :id, :string, required: true,
                           doc: "The input's DOM id: the label's for, and the start of every other id the field renders."
      option :label, :string, doc: "The field's label, always rendered for assistive technology (required without labelled_by:)."
      option :labelled_by, :string, doc: "The id of an element that names the input: renders the control alone, with no field."
      option :described_by, :string, doc: "More ids that describe the input, after the field's own."
      option :calendar_label, :string, doc: "The calendar dialog's accessible name (\"Choose date\")."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the field."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the input."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :name, :string, doc: "The form param the ISO date posts under, from a hidden field."
      option :value, ActiveModel::Type::Value.new, doc: "The date: an ISO string (yyyy-mm-dd) or a Date."
      option :placeholder, :string, doc: "What the empty field shows (\"Select a date\")."
      option :date_format, :symbol, default: :date_long,
                                    doc: "How the field writes the date: date_long (March 21, 2026), date (Mar 21, 2026), " \
                                         "date_weekday (Sat, Mar 21, 2026) or system_date (2026-03-21)."
      option :min, ActiveModel::Type::Value.new, doc: "The earliest date that can be typed or picked."
      option :max, ActiveModel::Type::Value.new, doc: "The latest date that can be typed or picked."
      option :today, ActiveModel::Type::Value.new,
                     doc: "The day the calendar rings as today and opens on without a value (Date.current by default)."
      option :week_start, :integer, default: 0, doc: "The calendar's first weekday column, 0 for Sunday to 6 for Saturday."
      option :entry_error_behavior, :symbol,
                                    doc: "complete shows a real-date or range error as soon as the typed date is whole; " \
                                         "blur_or_enter waits for Enter or blur. Unset, the form layout's default, else complete."
      option :clear, :boolean, default: false, doc: "Shows a clear button at the box's end while a date is set."
      option :size, :symbol, default: :md, doc: "The field's height: sm 28px, md 32px, lg 36px."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, which keeps its tab stops (aria-disabled, read only) and opens nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the field and the input's description."
      option :loading, :boolean, default: false, doc: "Shows a spinner, sets aria-busy, and holds typing and picking."
      option :status, :symbol, doc: "error, warning or success: the field's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the field with a glyph inside it; detached " \
                                            "floats it below; tooltip shows only the glyph, a button that shows the message."
      option :live_status, :boolean, default: false,
                                     doc: "The status can change in the browser: a host's script writes the field's status and " \
                                          "message values (astryx-component-field's live_status:). With labelled_by:, the field " \
                                          "that composes the box is live, and the box joins its seam."

      validates :size, inclusion: { in: SIZES }
      validates :date_format, inclusion: { in: DATE_FORMATS }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :entry_error_behavior, inclusion: { in: ENTRY_ERROR_BEHAVIORS }, allow_nil: true
      validates :week_start, inclusion: { in: 0..6 }

      part "astryx-component-date-input", "The control: the box, its calendar, the hidden value and the live region",
           states: {
             "data-size" => { condition: "always - the field's height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-loading" => "set when loading: is",
             "data-has-value" => "a date is set (the controller flips it)",
             "data-rejected" => "the typed text is not a date the field takes (the controller sets it)",
             "data-own-error" => "the rejection shows its own message and glyph, no host's error with a message winning over " \
                                 "it (the controller sets it)"
           }
      part "astryx-component-date-input-box", "The bordered box: the calendar button, the input and the end controls"
      part "popover-trigger", "The calendar button at the box's start, named Open calendar or Close calendar: Poetry's " \
                              "popover finds it by this slot"
      part "astryx-component-date-input-toggle", "The calendar button of a disabled or busy field, which opens nothing"
      part "astryx-component-date-input-input", "The text input, role=combobox, aria-haspopup=dialog"
      part "astryx-component-date-input-spinner", "With loading: the spinner"
      part "astryx-component-date-input-clear", "The clear button's wrapper, shown while a date is set"
      part "astryx-component-date-input-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-date-input-entry-glyph", "The error glyph a rejected entry shows in the status glyph's place"
      part "astryx-component-date-input-value", "The hidden field posting the ISO date under name:"
      part "astryx-component-date-input-alert", "The assertive live region that says a rejection"
      part "astryx-component-date-input-entry-error", "The status a rejected entry shows in place of the field's own"
      part "astryx-component-date-input-panel", "The calendar's panel: Poetry's popover content wearing the popover, " \
                                                "button and calendar restyles"
      part "astryx-component-date-input-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                         "controller stamps in the glyph's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }

      # Checks the label and the dates.
      # @api private
      def before_render
        raise ArgumentError, "astryx_component_date_input needs label: or labelled_by:" if label.blank? && labelled_by.blank?

        [ value, min, max, today ].each { |date| to_date(date) }
      end

      # The field round the control, or the control alone with labelled_by:.
      # @api private
      def call
        return control if labelled_by.present?

        render(field) { safe_join([ control, entry_status ].compact) }
      end

      # The control's attributes: its size, status and states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-loading"] = "" if loading
        attrs["data-has-value"] = "" if date
        super(attrs.compact)
      end

      # The input's id.
      def input_id = id

      # The text the field shows for a date, in date_format:.
      def format_date(day) = day&.strftime(STRFTIME.fetch(date_format.to_sym))

      # The committed date, as an ISO string.
      # @api private
      def iso_value = date&.iso8601.to_s

      # The date format's name, for the controller.
      # @api private
      def format_name = date_format.to_s

      # The bounds as ISO strings, for the controller.
      # @api private
      def min_iso = to_date(min)&.iso8601.to_s

      # @api private
      def max_iso = to_date(max)&.iso8601.to_s

      # The month the calendar rests on without a date, "yyyy-mm".
      # @api private
      def month_key = (date || today_date).strftime("%Y-%m")

      # The entry error behaviour, dashed, or blank to read the form layout's.
      # @api private
      def behavior_name = entry_error_behavior.to_s.dasherize

      # The words the controller writes: the rejections and the button's two names.
      # @api private
      def messages
        { invalid: say(:invalid), nonexistent: say(:nonexistent), outOfRange: range_message, open: say(:open), close: say(:close) }
      end

      # Whether the field takes no typing or picking: disabled or busy.
      # @api private
      def inert? = disabled || loading

      # Whether the disabled field explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      private

      def date = @date ||= to_date(value)

      def today_date = @today_date ||= to_date(today) || Date.current

      def to_date(raw)
        case raw
        when nil, "" then nil
        when Date then raw.to_date
        when Time then raw.to_date
        else Date.iso8601(raw.to_s)
        end
      rescue Date::Error
        raise ArgumentError, "astryx_component_date_input takes ISO dates (yyyy-mm-dd), not #{raw.inspect}"
      end

      # The out-of-range rejection: it names the bounds the field has, in its format.
      def range_message
        low = format_date(to_date(min))
        high = format_date(to_date(max))
        if low && high then say(:range_both, min: low, max: high)
        elsif low then say(:range_min, min: low)
        elsif high then say(:range_max, max: high)
        else say(:range_other)
        end
      end

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant:, live_status:
        )
      end

      def control
        parts = [ opener, value_field, alert_region, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # Enabled: Poetry's popover holding the calendar, the box its composed
      # trigger. Disabled or busy: the box alone, inside Poetry's tooltip
      # when it says why.
      def opener
        return disabled_tooltip if disabled_message?
        return box if inert?

        options = { id: "#{id}-popover", label: calendar_label.presence || say(:dialog), side: :bottom, align: :start, side_offset: 4,
                    content_class: panel_class }
        render(Poetry::Ui::Popover::Component.new(**options)) do |popover|
          popover.with_trigger(compose: true) { |wiring| box(toggle_wiring: flat(wiring)) }
          calendar
        end
      end

      def panel_class
        [ "astryx-component-popover astryx-component-button astryx-component-calendar astryx-component-popover-padding-0",
          css(:panel) ].compact_blank.join(" ")
      end

      def calendar
        render(Poetry::Ui::Calendar::Component.new(selected: date, month: date || today_date, min: to_date(min), max: to_date(max),
                                                   today: to_date(today), week_start:, outside_days: :disabled))
      end

      def disabled_tooltip
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) { |wiring| box(tip: tip_wiring(wiring)) }
          disabled_message
        end
      end

      # The tooltip's wiring goes on the box, so the input keeps its own
      # aria-describedby. Hover anywhere on the box opens it, and so does
      # focus on the button or the input inside: the focus and blur actions
      # become focusin and focusout.
      def tip_wiring(wiring)
        attrs = flat(wiring).merge("id" => wiring[:id] || wiring["id"]).except("data-poetry--core--popper-target")
        attrs["data-action"] = attrs["data-action"].to_s.gsub(Regexp.union(FOCUS_ACTIONS.keys), FOCUS_ACTIONS)
        attrs.compact_blank
      end

      # A composed trigger's wiring, flat: data-* and aria-* keys as attribute names.
      def flat(wiring)
        data = wiring.fetch(:data, {}).to_h { |key, value| [ "data-#{key.to_s.dasherize}", value ] }
        wiring.except(:data).transform_keys(&:to_s).merge(data)
      end

      # The box: the calendar button, the input, the spinner, the clear
      # button, then the status glyphs; with live_status: each status's
      # glyph in a template beside the host's.
      def box(toggle_wiring: nil, tip: nil)
        glyph = status_glyph(status, status_message) if status
        parts = [ toggle(toggle_wiring), input_tag, spinner, clear_button, glyph, *glyph_templates, entry_glyph ]
        attrs = element_attributes(:box, { "class" => css(:box) })
        attrs = attrs.merge(tip) if tip
        element_tag(:div, safe_join(parts.compact), **attrs)
      end

      # The calendar button: the popover's trigger, or, on an inert field,
      # a button that keeps its tab stop and opens nothing.
      def toggle(wiring)
        glyph = render(Poetry::Ui::Icon::Component.new(name: :calendar))
        attrs = { "type" => "button", "aria-label" => say(:open) }
        if wiring
          attrs.merge!(wiring)
          attrs["data-slot"] = "popover-trigger"
        else
          attrs["data-slot"] = "astryx-component-date-input-toggle"
          attrs["aria-disabled"] = "true"
          attrs["aria-describedby"] = "#{id}-disabled-reason" if disabled_message?
        end
        element_tag(:button, glyph, **element_attributes(:toggle, attrs))
      end

      def input_tag
        attrs = {
          "type" => "text", "role" => "combobox", "autocomplete" => "off", "aria-autocomplete" => "none",
          "aria-haspopup" => "dialog", "aria-expanded" => "false", "placeholder" => placeholder.presence || say(:placeholder),
          "value" => format_date(date).to_s
        }
        attrs.merge!("readonly" => true, "aria-disabled" => "true") if inert?
        attrs["aria-busy"] = "true" if loading
        attrs.merge!(control_attributes)
        element_tag(:input, **element_attributes(:input, attrs.compact))
      end

      # The field's wiring (id, description, status, required), or, alone,
      # the id and the element that names it; then described_by:'s ids. The
      # field's seam writes aria-invalid and aria-describedby only on an
      # inert box: this box's controller keeps them otherwise, for the
      # host's status and the rejection together.
      def control_attributes
        attrs = labelled_by.present? ? { "id" => id, "aria-labelledby" => labelled_by } : field.control_attributes.dup
        attrs.delete("data-#{FIELD}-target") unless inert?
        attrs["aria-invalid"] = "true" if attrs["aria-invalid"] || status&.to_sym == :error
        attrs["aria-required"] = "true" if required && !optional
        reason = "#{id}-disabled-reason" if disabled_message?
        described = [ attrs["aria-describedby"], described_by.presence, reason ].compact.join(" ")
        attrs["aria-describedby"] = described.presence
        attrs.compact
      end

      def spinner
        return unless loading

        element_tag(:span, render(Community::AstryxComponentSpinner::Component.new(size: :sm)),
                    **element_attributes(:spinner, { "aria-hidden" => "true" }))
      end

      # The clear button: a ghost icon button with the original's "Clear"
      # tooltip, named "Clear <label>"; shown while a date is set.
      def clear_button
        return if inert? || !clear

        name = say(:clear, label: label.presence || "date")
        tip = render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200,
                                                        content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(variant: :ghost, size: :"icon-xs", label: name) { render(Poetry::Ui::Icon::Component.new(name: :x)) }
          say(:clear_tip)
        end
        element_tag(:div, tip, **element_attributes(:clear))
      end

      # The status glyph inside the field: plain beside an attached
      # message, a button that shows the message for the tooltip variant,
      # none for a detached one.
      def status_glyph(type, message)
        return if status_variant.to_sym == :detached

        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(type.to_sym)))
        if status_variant.to_sym == :tooltip && message.present?
          return element_tag(:span, status_tip(type, glyph, message), **element_attributes(:status, { "data-status" => type.to_s }))
        end

        element_tag(:span, glyph, **element_attributes(:status, { "data-status" => type.to_s, "aria-hidden" => "true" }))
      end

      def status_tip(type, glyph, message)
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(variant: :ghost, size: :"icon-xs", label: say(type.to_sym)) { glyph }
          message
        end
      end

      # With live_status: each status's glyph in a template, for the field's
      # controller to stamp. The tooltip variant's glyph is a button whose
      # tooltip takes the message the controller writes in; beside it, the
      # plain glyph for a status with no message.
      def glyph_templates
        return [] unless live_status && status_variant.to_sym != :detached

        STATUSES.flat_map do |type|
          if status_variant.to_sym == :tooltip
            words = element_tag(:span, type.to_s, "data-astryx-component-field-message" => "")
            [ glyph_template(type, status_glyph(type, words)), glyph_template(type, status_glyph(type, nil), plain: true) ]
          else
            [ glyph_template(type, status_glyph(type, nil)) ]
          end
        end
      end

      def glyph_template(type, glyph, plain: false)
        attrs = { "data-status" => type.to_s, "data-plain" => ("" if plain) }.compact
        element_tag(:template, glyph, **element_attributes(:glyph_template, attrs))
      end

      # The error glyph a rejected entry shows, unless the message floats
      # detached under the field.
      def entry_glyph
        return if inert? || (labelled_by.blank? && status_variant.to_sym == :detached)

        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(:error))),
                    **element_attributes(:entry_glyph, { "aria-hidden" => "true" }))
      end

      # The status a rejected entry shows: the field's status box in its
      # variant, hidden until the controller writes a rejection into it;
      # with the tooltip variant, a message for assistive technology only.
      # The control alone has none.
      def entry_status
        return if inert?

        attrs = { "id" => "#{id}-entry-error", "hidden" => true }
        variant = status_variant.to_sym
        if variant == :tooltip
          return element_tag(:span, say(:invalid), **element_attributes(:entry_error, attrs.merge("data-variant" => "message")))
        end

        render(Community::AstryxComponentFieldStatus::Component.new(type: "error", message: say(:invalid), variant: variant.to_s,
                                                                    **attrs.merge("data-entry-error" => "").symbolize_keys))
      end

      def value_field
        return if name.blank?

        element_tag(:input, **element_attributes(:value, { "type" => "hidden", "name" => name, "value" => iso_value }))
      end

      def alert_region
        return if inert?

        element_tag(:div, "", **element_attributes(:alert, { "role" => "alert", "aria-live" => "assertive" }))
      end

      def disabled_reason
        return unless disabled_message?

        content_tag(:span, disabled_message, id: "#{id}-disabled-reason", hidden: true)
      end

      def say(key, **values)
        t("community.astryx_component_date_input.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module AstryxComponentDateRangeInput
    # A field for a start and an end date picked from a calendar: a button
    # showing the range ("Mar 1 – Mar 10", the year added when the range
    # leaves the current one) or the placeholder, with a calendar button at
    # its start, opening Poetry's popover under it, start-aligned. The
    # panel holds a column of preset ranges beside two linked months of
    # Poetry's calendar in range mode under one header: the first pick
    # marks a start, the second ends the range in date order, commits it
    # and closes the panel. The value is a pair of ISO dates; name: posts
    # them as name[start] and name[end] from hidden fields, with or without
    # JavaScript.
    #
    # min: and max: disable the days outside them; min_range_span: and
    # max_range_span: (counting both ends) disable the days too near or too
    # far from a marked start. A preset whose range breaks any of them is
    # shown and cannot be chosen. clear: adds a clear button at the box's
    # end while a range is set.
    #
    # The label, description, marks, label tooltip and status are the
    # astryx-component-field item's. labelled_by: renders the control
    # alone, named by another element, with no field round it and no
    # message of its own; described_by: adds the ids that describe it.
    #
    # Adapted from Astryx's DateRangeInput (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/DateRangeInput/DateRangeInput.tsx and
    # DateRangePresetList.tsx at v0.7.22, the picking rules from
    # Calendar/calendarPicking.ts, the opening month from
    # Calendar/getInitialFocusDate.ts, the two-month header from
    # Calendar/Calendar.tsx and Calendar/styles.ts, the field surface from
    # Field/inputStyles.stylex.ts and Field/InputClearButton.tsx and the
    # status glyph from hooks/useInputStatusIcon.tsx.
    #
    # @example A report period with two presets the host computes
    #   <% today = Date.current %>
    #   <%= astryx_component_date_range_input(id: "period", name: "period", label: "Date range", today:,
    #         presets: [{ label: "Last 7 days", start: today - 6, end: today }, { label: "Last 30 days", start: today - 29, end: today }]) %>
    #
    # @example A booking window of at most a week
    #   <%= astryx_component_date_range_input(id: "stay", name: "stay", label: "Stay", value: { start: "2026-03-09", end: "2026-03-12" },
    #                                         min: "2026-03-01", max: "2026-04-30", max_range_span: 7) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_date_range_input

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      IDENTIFIER = "community--astryx-component-date-range-input"
      # The tooltip's focus and blur actions, as they read on the box.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze
      private_constant :FOCUS_ACTIONS

      # The original's English, the default of each lookup.
      ENGLISH = {
        placeholder: "Select date range", dialog: "Choose date range", open: "Open calendar", close: "Close calendar",
        clear: "Clear %{label}", clear_tip: "Clear", trigger: "%{label}: %{value}", range: "%{start} – %{end}",
        months: "%{first} – %{second}", presets: "Preset date ranges", previous: "Previous month", next: "Next month",
        required: "Required", start_picked: "Start date %{date}. Select an end date.",
        range_picked: "Selected range: %{start} to %{end}.", start_cleared: "Cleared start date %{date}. Select a start date.",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "value: is { start:, end: } (ISO dates or Date objects), [start, end] or a Date range; name: posts name[start] and name[end].",
        "presets: is [{ label:, start:, end: }] with dates the host computes (Date.current - 6 .. Date.current for the last 7 days).",
        "Listen for community--astryx-component-date-range-input:change (detail { value }, { start, end } or null) to act on a range.",
        "Inside another control, render it alone with labelled_by: the id of the element that names it; described_by: adds " \
        "the ids that describe it."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER, unless: :inert? do
            register
            value :value, from: :interval
            value :min, from: :min_iso
            value :max, from: :max_iso
            value :min_span, from: :min_span_count
            value :max_span, from: :max_span_count
            value :today, from: :today_iso
            value :months, from: :month_count
            value :week_start
            value :month_names, from: :month_names_list
            value :short_month_names, from: :short_month_names_list
            value :messages
            action :opened, on: "poetry:popover:open"
            action :closed, on: "poetry:popover:closed"
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :box do
          controller(:popper) { target :anchor }
          controller(IDENTIFIER, unless: :inert?) { target :box }
        end
        on :toggle do
          controller IDENTIFIER, unless: :inert? do
            target :toggle
            action :toggle, on: :click
          end
        end
        on :trigger do
          controller(IDENTIFIER, unless: :inert?) { target :trigger }
        end
        on :clear do
          controller IDENTIFIER, unless: :inert? do
            target :clear
            action :clear, on: :click
          end
        end
        on :start_value do
          controller(IDENTIFIER, unless: :inert?) { target :start }
        end
        on :end_value do
          controller(IDENTIFIER, unless: :inert?) { target :end }
        end
        on :announcer do
          controller(IDENTIFIER, unless: :inert?) { target :announcer }
        end
      end

      option :id, :string, required: true,
                           doc: "The trigger's DOM id: the label's for, and the start of every other id the field renders."
      option :label, :string, doc: "The field's label, always rendered for assistive technology (required without labelled_by:)."
      option :labelled_by, :string, doc: "The id of an element that names the trigger: renders the control alone, with no field."
      option :described_by, :string, doc: "More ids that describe the trigger, after the field's own."
      option :calendar_label, :string, doc: "The calendar dialog's accessible name (\"Choose date range\")."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the field."
      option :required, :boolean, default: false, doc: "Shows the Required mark and describes the trigger as required."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :name, :string, doc: "The form param the range posts under, as name[start] and name[end] (ISO dates)."
      option :value, ActiveModel::Type::Value.new,
                     doc: "The range: { start:, end: } of ISO strings or Dates, [start, end], or a Date range. Unset, none."
      option :placeholder, :string, doc: "What the trigger shows without a range (\"Select date range\")."
      option :presets, ActiveModel::Type::Value.new,
                       doc: "Quick ranges beside the calendar: [{ label:, start:, end: }], the dates ISO strings or Dates."
      option :min, ActiveModel::Type::Value.new, doc: "The earliest date that can be picked."
      option :max, ActiveModel::Type::Value.new, doc: "The latest date that can be picked."
      option :min_range_span, :integer,
                              doc: "The fewest days a range may span, both ends counted: days nearer a marked start are disabled."
      option :max_range_span, :integer,
                              doc: "The most days a range may span, both ends counted: days farther from a marked start are disabled."
      option :number_of_months, :integer, default: 2, doc: "The months the calendar shows side by side: 1 or 2."
      option :today, ActiveModel::Type::Value.new,
                     doc: "The day the calendar rings as today, opens on without a range and reads the year against " \
                          "(Date.current by default)."
      option :week_start, :integer, default: 0, doc: "The calendar's first weekday column, 0 for Sunday to 6 for Saturday."
      option :clear, :boolean, default: true, doc: "Shows a clear button at the box's end while a range is set."
      option :size, :symbol, default: :md, doc: "The field's height: sm 28px, md 32px, lg 36px."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, which keeps its tab stop (aria-disabled) and opens nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the field and the trigger's description."
      option :loading, :boolean, default: false, doc: "Dims the field, shows a spinner, sets aria-busy and opens nothing."
      option :status, :symbol, doc: "error, warning or success: the field's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the field with a glyph inside it; detached " \
                                            "floats it below; tooltip shows only the glyph, a button that shows the message."

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :number_of_months, inclusion: { in: [ 1, 2 ] }
      validates :week_start, inclusion: { in: 0..6 }

      part "astryx-component-date-range-input",
           "The control: the box, its calendar, the hidden fields and the live region",
           states: {
             "data-size" => { condition: "always - the field's height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-loading" => "set when loading: is",
             "data-has-value" => "a range is set (the controller flips it)"
           }
      part "astryx-component-date-range-input-box", "The bordered box: the calendar button, the trigger and the end controls"
      part "astryx-component-date-range-input-toggle", "The calendar button at the box's start, out of the tab order, named " \
                                                       "Open calendar or Close calendar"
      part "popover-trigger", "The trigger: a button showing the range or the placeholder, named \"<label>: <range>\"; " \
                              "Poetry's popover finds it by this slot"
      part "astryx-component-date-range-input-trigger", "The trigger of a disabled or busy field, which opens nothing"
      part "astryx-component-date-range-input-spinner", "With loading: the spinner"
      part "astryx-component-date-range-input-clear", "The clear button's wrapper, shown while a range is set"
      part "astryx-component-date-range-input-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-date-range-input-start-value", "The hidden field posting the start under name[start]"
      part "astryx-component-date-range-input-end-value", "The hidden field posting the end under name[end]"
      part "astryx-component-date-range-input-announcer", "The polite live region that says each pick"
      part "astryx-component-date-range-input-panel", "The dialog: Poetry's popover content wearing the popover, button and " \
                                                      "calendar restyles"
      part "astryx-component-date-range-input-scroller", "Scrolls the panel when it is taller than the window"
      part "astryx-component-date-range-input-layout", "The presets and the calendar side by side, stacked when they do not fit"
      part "astryx-component-date-range-input-presets", "The group of preset buttons, named Preset date ranges"
      part "astryx-component-date-range-input-preset", "One preset; aria-current while it is the range, aria-disabled when it " \
                                                       "breaks a bound"
      part "astryx-component-date-range-input-pane", "The calendar: the header over the months"
      part "astryx-component-date-range-input-header", "The previous and next month buttons round the months' names"
      part "astryx-component-date-range-input-caption", "The months shown (\"March 2026 – April 2026\")"
      part "astryx-component-date-range-input-months", "The months side by side, each a poetry_calendar in range mode"

      # Checks the label, the dates and the presets.
      # @api private
      def before_render
        if label.blank? && labelled_by.blank?
          raise ArgumentError, "astryx_component_date_range_input needs label: or labelled_by:"
        end

        [ min, max, today ].each { |date| to_date(date) }
        range
        preset_list
      end

      # The field round the control, or the control alone with labelled_by:.
      # @api private
      def call
        return control if labelled_by.present?

        render(field) { control }
      end

      # The control's attributes: its size, status and states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-loading"] = "" if loading
        attrs["data-has-value"] = "" if range
        super(attrs.compact)
      end

      # The range as an ISO interval ("2026-03-01/2026-03-31"), or empty.
      # @api private
      def interval = range ? range.map(&:iso8601).join("/") : ""

      # The bounds as ISO strings, for the controller.
      # @api private
      def min_iso = min_date&.iso8601.to_s

      # @api private
      def max_iso = max_date&.iso8601.to_s

      # The span limits, 0 for none.
      # @api private
      def min_span_count = min_range_span.to_i

      # @api private
      def max_span_count = max_range_span.to_i

      # The day the year and the opening month are read against.
      # @api private
      def today_iso = today_date.iso8601

      # The months shown, 1 or 2.
      # @api private
      def month_count = number_of_months == 1 ? 1 : 2

      # The localized month names, January first.
      # @api private
      def month_names_list = @month_names_list ||= I18n.t("date.month_names").drop(1)

      # The localized short month names, January first.
      # @api private
      def short_month_names_list = @short_month_names_list ||= I18n.t("date.abbr_month_names").drop(1)

      # The words the controller writes.
      # @api private
      def messages
        {
          placeholder: placeholder_text, range: say(:range, start: "{start}", end: "{end}"),
          months: say(:months, first: "{first}", second: "{second}"), open: say(:open), close: say(:close),
          startPicked: say(:start_picked, date: "{date}"), rangePicked: say(:range_picked, start: "{start}", end: "{end}"),
          startCleared: say(:start_cleared, date: "{date}"),
          trigger: (say(:trigger, label:, value: "{value}") if labelled_by.blank?)
        }.compact
      end

      # Whether the field opens nothing: disabled or busy.
      # @api private
      def inert? = disabled || loading

      # Whether the disabled field explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      private

      # The range as two Dates, or nil.
      def range
        return @range if defined?(@range)

        @range = parse_range(value)
      end

      def parse_range(raw)
        pair = case raw
        when nil, "" then return nil
        when ::Range then [ raw.begin, raw.end ]
        when Array then raw
        when Hash then [ raw[:start] || raw["start"], raw[:end] || raw["end"] ]
        when String then raw.split("/", 2)
        else raise ArgumentError, "astryx_component_date_range_input takes value: { start:, end: }, not #{raw.inspect}"
        end
        first, last = pair.map { |date| to_date(date) }
        raise ArgumentError, "astryx_component_date_range_input's value: needs both start and end" unless first && last

        [ first, last ]
      end

      def to_date(raw)
        case raw
        when nil, "" then nil
        when Date then raw.to_date
        when Time then raw.to_date
        else Date.iso8601(raw.to_s)
        end
      rescue Date::Error
        raise ArgumentError, "astryx_component_date_range_input takes ISO dates (yyyy-mm-dd), not #{raw.inspect}"
      end

      def min_date = @min_date ||= to_date(min)

      def max_date = @max_date ||= to_date(max)

      def today_date = @today_date ||= to_date(today) || Date.current

      def placeholder_text = placeholder.presence || say(:placeholder)

      # The presets with their dates read and whether they break a bound.
      def preset_list
        @preset_list ||= Array(presets).map do |preset|
          preset = preset.to_h.symbolize_keys
          first = to_date(preset[:start])
          last = to_date(preset[:end])
          raise ArgumentError, "each preset needs label:, start: and end:" unless preset[:label].present? && first && last

          { label: preset[:label].to_s, start: first, end: last, disabled: !allowed?(first, last) }
        end
      end

      # Whether a range keeps to the bounds and the span limits.
      def allowed?(first, last)
        span = (last - first).to_i.abs + 1
        return false if max_range_span && span > max_range_span
        return false if min_range_span && span < min_range_span

        [ first, last ].none? { |day| (min_date && day < min_date) || (max_date && day > max_date) }
      end

      # The trigger's text for the range: the short month and day, with
      # the year unless both ends fall in today's year.
      def range_text
        return unless range

        first, last = range
        bare = first.year == last.year && first.year == today_date.year
        say(:range, start: short_date(first, bare), end: short_date(last, bare))
      end

      def short_date(day, bare)
        text = "#{short_month_names_list[day.month - 1]} #{day.day}"
        bare ? text : "#{text}, #{day.year}"
      end

      # The first month shown: the range's start, else today kept between
      # the bounds, moved back so the last month shown does not pass max:.
      def first_month
        @first_month ||= begin
          day = if range then keep_last_pane(range.first)
          elsif min_date && today_date < min_date then min_date
          elsif max_date && today_date > max_date then latest_first_month
          else keep_last_pane(today_date)
          end
          day.beginning_of_month
        end
      end

      def latest_first_month
        shifted = max_date.beginning_of_month << (month_count - 1)
        min_date && shifted < min_date.beginning_of_month ? min_date : shifted
      end

      def keep_last_pane(day)
        return day if max_date.nil? || month_count == 1

        month = day.beginning_of_month
        latest = max_date.beginning_of_month << (month_count - 1)
        return day if month <= latest || month > max_date.beginning_of_month
        return latest if min_date.nil? || latest >= min_date.beginning_of_month

        month > min_date.beginning_of_month ? min_date : day
      end

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled: inert?,
          status:, status_message:, status_variant:
        )
      end

      def control
        parts = [ opener, *value_fields, alert_region, required_note, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # Enabled: Poetry's popover holding the presets and the calendar, the
      # box its anchor and the trigger its composed trigger. Disabled or
      # busy: the box alone, inside Poetry's tooltip when it says why.
      def opener
        return disabled_tooltip if disabled_message?
        return box if inert?

        options = { id: "#{id}-popover", label: calendar_label.presence || say(:dialog), side: :bottom, align: :start,
                    side_offset: 4, content_class: panel_class }
        render(Poetry::Ui::Popover::Component.new(**options)) do |popover|
          popover.with_trigger(compose: true) { |wiring| box(trigger_wiring: flat(wiring)) }
          panel
        end
      end

      def panel_class
        [ "astryx-component-popover astryx-component-button astryx-component-calendar astryx-component-popover-padding-0",
          css(:panel) ].compact_blank.join(" ")
      end

      def disabled_tooltip
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) { |wiring| box(tip: tip_wiring(wiring)) }
          disabled_message
        end
      end

      # The tooltip's wiring goes on the box, so the trigger keeps its own
      # aria-describedby. Hover anywhere on the box opens it, and so does
      # focus on the trigger: the focus and blur actions become focusin and
      # focusout.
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

      # The box: the calendar button, the trigger, the spinner, the clear
      # button, then the status glyph.
      def box(trigger_wiring: nil, tip: nil)
        parts = [ toggle, trigger_tag(trigger_wiring), spinner, clear_button, status_glyph ]
        attrs = element_attributes(:box)
        attrs = attrs.merge(tip) if tip
        element_tag(:div, safe_join(parts.compact), **attrs)
      end

      # The calendar button: out of the tab order, as the trigger is the
      # field's stop; it opens and closes the panel too.
      def toggle
        glyph = render(Poetry::Ui::Icon::Component.new(name: :calendar))
        attrs = { "type" => "button", "tabindex" => "-1", "aria-label" => say(:open) }
        attrs["aria-disabled"] = "true" if inert?
        element_tag(:button, glyph, **element_attributes(:toggle, attrs))
      end

      # The trigger: the popover's composed trigger, or, on an inert field,
      # a button that keeps its tab stop and opens nothing.
      def trigger_tag(wiring)
        attrs = { "type" => "button", "aria-haspopup" => "dialog", "aria-expanded" => "false" }
        if wiring
          attrs.merge!(wiring)
          attrs["data-slot"] = "popover-trigger"
        end
        attrs.merge!(name_attributes)
        attrs["aria-disabled"] = "true" if inert?
        attrs["aria-busy"] = "true" if loading
        attrs.merge!(control_attributes)
        element_tag(:button, range_text || placeholder_text, **element_attributes(:trigger, attrs))
      end

      # The trigger's name: "<label>: <range or placeholder>", or, alone,
      # the element that names it followed by its own text.
      def name_attributes
        return { "aria-labelledby" => "#{labelled_by} #{id}" } if labelled_by.present?

        { "aria-label" => say(:trigger, label:, value: range_text || placeholder_text) }
      end

      # The field's wiring (id, description, status), or, alone, the id;
      # then the Required note, described_by:'s ids and the disabled reason.
      # A button takes no aria-required, so the requirement is described.
      def control_attributes
        attrs = labelled_by.present? ? { "id" => id } : field.control_attributes.except("aria-required")
        attrs["aria-invalid"] = "true" if attrs["aria-invalid"] || status&.to_sym == :error
        notes = [ ("#{id}-required" if requirement_noted?), described_by.presence, ("#{id}-disabled-reason" if disabled_message?) ]
        described = [ attrs["aria-describedby"], *notes ].compact.join(" ")
        attrs["aria-describedby"] = described.presence
        attrs.compact
      end

      def spinner
        return unless loading

        element_tag(:span, render(Community::AstryxComponentSpinner::Component.new(size: :sm)),
                    **element_attributes(:spinner, { "aria-hidden" => "true" }))
      end

      # The clear button: a ghost icon button with the original's "Clear"
      # tooltip, named "Clear <label>"; shown while a range is set.
      def clear_button
        return if inert? || !clear

        name = say(:clear, label: label.presence || "date range")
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
      def status_glyph
        return unless status && status_variant.to_sym != :detached

        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(status.to_sym)))
        if status_variant.to_sym == :tooltip && status_message.present?
          return element_tag(:span, status_tip(glyph), **element_attributes(:status, { "data-status" => status.to_s }))
        end

        element_tag(:span, glyph, **element_attributes(:status, { "data-status" => status.to_s, "aria-hidden" => "true" }))
      end

      def status_tip(glyph)
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, content_class: "astryx-component-tooltip")) do |tip|
          tip.with_trigger(variant: :ghost, size: :"icon-xs", label: say(status.to_sym)) { glyph }
          status_message
        end
      end

      # The panel: the presets beside the calendar, in a scroller.
      def panel
        layout = element_tag(:div, safe_join([ preset_group, pane ].compact), **element_attributes(:layout))
        element_tag(:div, layout, **element_attributes(:scroller))
      end

      def preset_group
        return if preset_list.empty?

        buttons = preset_list.map { |preset| preset_button(preset) }
        element_tag(:div, safe_join(buttons), **element_attributes(:presets, { "role" => "group", "aria-label" => say(:presets) }))
      end

      # A preset: its range in data-start and data-end, aria-current while
      # it is the range, aria-disabled (still focusable) when it breaks a bound.
      def preset_button(preset)
        attrs = { "type" => "button", "data-start" => preset[:start].iso8601, "data-end" => preset[:end].iso8601 }
        attrs["aria-current"] = "true" if range == [ preset[:start], preset[:end] ]
        attrs["aria-disabled"] = "true" if preset[:disabled]
        element_tag(:button, preset[:label], **element_attributes(:preset, attrs))
      end

      # The calendar: one header of month buttons round the months' names,
      # over the months side by side.
      def pane
        header = element_tag(:div, safe_join([ step_button(-1), caption, step_button(1) ]), **element_attributes(:header))
        months = element_tag(:div, safe_join(calendars), **element_attributes(:months))
        element_tag(:div, safe_join([ header, months ]), **element_attributes(:pane))
      end

      def caption
        names = shown_months.map { |month| "#{month_names_list[month.month - 1]} #{month.year}" }
        text = names.one? ? names.first : say(:months, first: names.first, second: names.last)
        element_tag(:div, text, **element_attributes(:caption, { "aria-live" => "polite" }))
      end

      # A month button, aria-disabled while no day between the bounds lies
      # that way.
      def step_button(by)
        blocked = by.negative? ? min_date && min_date >= first_month : max_date && max_date <= shown_months.last.end_of_month
        options = { variant: :ghost, size: :icon, label: say(by.negative? ? :previous : :next),
                    "data-astryx-component-date-range-input-step" => by.to_s }
        options["aria-disabled"] = "true" if blocked
        render(Poetry::Ui::Button::Component.new(**options)) do |button|
          button.with_leading { render(Poetry::Ui::Icon::Component.new(name: by.negative? ? :"chevron-left" : :"chevron-right")) }
        end
      end

      def shown_months = @shown_months ||= Array.new(month_count) { |offset| first_month >> offset }

      def calendars
        shown_months.each_with_index.map do |month, index|
          render(Poetry::Ui::Calendar::Component.new(id: "#{id}-month-#{index + 1}", mode: :range, selected: range, month:,
                                                     min: min_date, max: max_date, today: to_date(today), week_start:,
                                                     outside_days: :disabled))
        end
      end

      def value_fields
        return [] if name.blank?

        start_iso, end_iso = range&.map(&:iso8601)
        [ element_tag(:input, **element_attributes(:start_value, { "type" => "hidden", "name" => "#{name}[start]",
                                                                   "value" => start_iso.to_s })),
          element_tag(:input, **element_attributes(:end_value, { "type" => "hidden", "name" => "#{name}[end]",
                                                                 "value" => end_iso.to_s })) ]
      end

      def alert_region
        return if inert?

        element_tag(:div, "", **element_attributes(:announcer, { "role" => "status" }))
      end

      # Whether the trigger is described as required.
      def requirement_noted? = required && !optional

      def required_note
        return unless requirement_noted?

        content_tag(:span, say(:required), id: "#{id}-required", hidden: true)
      end

      def disabled_reason
        return unless disabled_message?

        content_tag(:span, disabled_message, id: "#{id}-disabled-reason", hidden: true)
      end

      def say(key, **values)
        t("community.astryx_component_date_range_input.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end

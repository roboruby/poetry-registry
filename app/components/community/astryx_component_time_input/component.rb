# frozen_string_literal: true

module Community
  module AstryxComponentTimeInput
    # A field for a time of day, typed as text: "2:30 pm", "14:30", "2pm"
    # or "1430" all read, and leaving the field writes the time back in
    # the field's own form ("2:30 PM" in a 12-hour field, "14:30" in a
    # 24-hour one). A leading clock glyph marks it; the value is an ISO
    # time (HH:MM, or HH:MM:SS with seconds:) posted from a hidden field.
    #
    # Each keystroke that reads as an allowed time commits it at once.
    # Text that reads as no time, or a time outside min: and max:, stays
    # as typed and is refused: the field turns to the error edge, its text
    # to the muted colour, the input to aria-invalid, and "Invalid time"
    # shows as the field's status in place of a warning or success the
    # host set (an error message the host set stays, and the refusal is
    # still announced). A refusal shows at Enter or blur, or, for a time
    # outside the bounds that is typed out in full, at once.
    #
    # ArrowUp and ArrowDown step the committed time by increment: minutes,
    # wrapping round midnight, and do nothing past min: or max:; from an
    # empty field the first step starts at the browser's clock. The
    # stepped time is announced politely. clear: puts a clear button at
    # the field's end while a time is set.
    #
    # The label, description, marks, label tooltip and status are the
    # astryx-component-field item's. labelled_by: renders the box alone,
    # named by another element, with no field round it, for a control
    # that composes this one.
    #
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s (the box's glyph for each
    # status), and a host's script sets or clears the status by writing the
    # field's status and message values. The seam meets the refusal as the
    # original's entry-error report does: Invalid time takes the place of a
    # warning, a success or an error with no message, a host's error with a
    # message wins over it, and when either ends the other shows. This
    # box's controller keeps the input's aria-invalid and aria-describedby
    # for both. With labelled_by:, live_status: says the field that
    # composes the box is live: the box carries the edge and the glyph for
    # that field's controller, and reads its status for aria-invalid.
    #
    # Adapted from Astryx's TimeInput (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/TimeInput/ (TimeInput.tsx, useTypedTime.ts) at
    # v0.7.22, the parsing and formatting from utils/timeParser.ts and
    # utils/timeFormat.ts, the field surface from Field/inputStyles.stylex.ts,
    # Field/inputDisabledFocus.ts and Field/InputClearButton.tsx, the status
    # glyph from hooks/useInputStatusIcon.tsx.
    #
    # @example An empty time field
    #   <%= astryx_component_time_input(id: "start", name: "start_time", label: "Time") %>
    #
    # @example Evening seating between two bounds, with a clear button
    #   <%= astryx_component_time_input(id: "dinner", name: "dinner", label: "Dinner reservation", min: "17:00", max: "22:00",
    #                                   description: "Evening seating: 5 PM - 10 PM", clear: true) %>
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_time_input(id: "pickup", name: "pickup_at", label: "Pickup time", live_status: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_time_input

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      HOUR_FORMATS = %i[h12 h24].freeze
      ENTRY_ERROR_BEHAVIORS = %i[complete blur_or_enter].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      IDENTIFIER = "community--astryx-component-time-input"
      FIELD = Community::AstryxComponentField::Component::CONTROLLER
      # An ISO time as the original's createISOTimeString reads it: digits
      # only, a fraction of a second dropped.
      ISO = /\A\s*(\d{1,2}):(\d{1,2})(?::(\d{1,2})(?:\.\d+)?)?\s*\z/
      # Locales whose clock reads in twelve hours, as the browser's Intl
      # resolves them: these English regions, and these languages anywhere.
      TWELVE_HOUR_REGIONS = %w[en en-US en-CA en-AU en-NZ en-IN en-PH es-US zh-TW].freeze
      TWELVE_HOUR_LANGUAGES = %w[hi ko ar bn ur fil].freeze

      # The original's English, the default of each lookup.
      ENGLISH = {
        placeholder: "Select a time", invalid: "Invalid time", clear: "Clear %{label}",
        hint_h12: "e.g., 2:30 PM", hint_h24: "e.g., 14:30", am: "AM", pm: "PM",
        error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "value:, min: and max: are ISO times (\"14:30\" or \"14:30:45\"); name: posts the ISO time from a hidden field, " \
        "never the typed text.",
        "Listen for community--astryx-component-time-input:change (detail { value }, null when cleared) to act on a time.",
        "Leave hour_format: unset so the field follows the locale's clock; set it only when the field itself needs one."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-time-input" do
            register
            value :time, from: :iso_value
            value :hour_format, from: :resolved_hour_format
            value :seconds
            value :increment
            value :min, from: :iso_min
            value :max, from: :iso_max
            value :disabled
            value :loading
            value :invalid, from: :error_status?
            value :caller_message, from: :error_message?
            value :entry_error_behavior, from: :entry_error_behavior_name
            value :described_by, from: :described_by_ids
            value :placeholder, from: :placeholder_text
            value :hint, from: :hint_text
            value :am, from: :am_word
            value :pm, from: :pm_word
            value :invalid_text, from: :invalid_text
            value :live, from: :live_status
            action :morphed, on: "turbo:morph-element"
          end
          controller(FIELD) { target :edge, if: :live_status }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on :box do
          controller :"community--astryx-component-time-input" do
            target :box
            action :press, on: :click
            action :reveal, on: :focusin, if: :disabled_message?
            action :conceal, on: :focusout, if: :disabled_message?
          end
        end
        on :input do
          controller :"community--astryx-component-time-input" do
            target :input
            action :typed, on: :input
            action :keydown, on: :keydown
            action :focused, on: :focus
            action :left, on: :blur
          end
        end
        on :value do
          controller(:"community--astryx-component-time-input") { target :value }
        end
        on :clear do
          controller :"community--astryx-component-time-input" do
            target :clear
            action :hold, on: :pointerdown
            action :clear, on: :click
          end
        end
        on :error do
          controller(:"community--astryx-component-time-input") { target :error }
        end
        on :alert do
          controller(:"community--astryx-component-time-input") { target :alert }
        end
        on :live do
          controller(:"community--astryx-component-time-input") { target :live }
        end
      end

      option :id, :string, doc: "The input's DOM id: the label's for, and the start of every other id the field renders."
      option :label, :string, required: true,
                              doc: "The field's label, always rendered for assistive technology (with labelled_by:, only in the clear button's name)."
      option :labelled_by, :string,
             doc: "The id of the element that names the input: the box renders alone, with no label, description or status."
      option :described_by, :string, doc: "More ids that describe the input, after the field's own."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the field."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the input."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :name, :string, doc: "The form param the ISO time posts under, from a hidden field; empty when no time is set."
      option :value, :string, doc: "The time, ISO (\"14:30\" or \"14:30:45\"), written in the field's form."
      option :placeholder, :string, doc: "The input's placeholder while empty (\"Select a time\")."
      option :hour_format, :symbol, doc: "h12 (\"2:30 PM\") or h24 (\"14:30\"); unset, the locale's clock."
      option :seconds, :boolean, default: false, doc: "Reads, writes and posts seconds."
      option :increment, :integer, default: 1, doc: "The minutes ArrowUp and ArrowDown step by."
      option :min, :string, doc: "The earliest time allowed, ISO; earlier times are refused."
      option :max, :string, doc: "The latest time allowed, ISO; later times are refused."
      option :clear, :boolean, default: false, doc: "Shows a clear button at the field's end while a time is set."
      option :entry_error_behavior, :symbol,
             doc: "complete shows a refused time typed out in full at once; blur_or_enter waits for Enter or blur. " \
                  "Unset, the enclosing form layout's default, else complete."
      option :size, :symbol, default: :md, doc: "The field's height: sm 28px, md 32px, lg 36px."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, which keeps its tab stop and reads only; the time still posts."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the field and the input's description."
      option :loading, :boolean, default: false, doc: "Shows a spinner in the field and sets aria-busy."
      option :autofocus, :boolean, default: false, doc: "Focuses the input when the page loads."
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
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :hour_format, inclusion: { in: HOUR_FORMATS }, allow_nil: true
      validates :entry_error_behavior, inclusion: { in: ENTRY_ERROR_BEHAVIORS }, allow_nil: true
      validates :increment, numericality: { only_integer: true, greater_than: 0 }
      validate :times_read

      part "astryx-component-time-input", "The control: the field box, the hidden value and the refusal's status, inside the field's column",
           states: {
             "data-size" => { condition: "always - the field's height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-loading" => "set when loading: is",
             "data-has-value" => "a time is set (the controller flips it)",
             "data-rejected" => "the typed text is refused (the controller sets it)",
             "data-own-error" => "the refusal shows its own Invalid time status (the controller sets it)"
           }
      part "astryx-component-time-input-box", "The bordered field: the clock, the input, the spinner, the clear button and the status glyph"
      part "astryx-component-time-input-icon", "The leading clock glyph"
      part "astryx-component-time-input-input", "The text input"
      part "astryx-component-time-input-spinner", "While loading, the spinner"
      part "astryx-component-time-input-clear", "The clear button, shown while a time is set"
      part "astryx-component-time-input-status", "The host's status glyph (a button with the tooltip variant)"
      part "astryx-component-time-input-invalid-glyph", "The refusal's error glyph, shown in place of the host's"
      part "astryx-component-time-input-value", "The hidden field posting the ISO time under name:"
      part "astryx-component-time-input-error", "The refusal's Invalid time status, hidden until the controller shows it"
      part "astryx-component-time-input-error-message", "With the tooltip variant, the refusal's message for assistive technology only"
      part "astryx-component-time-input-alert", "The alert region that announces a refusal"
      part "astryx-component-time-input-live", "The polite live region that says a stepped time"
      part "astryx-component-time-input-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                         "controller stamps in the glyph's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }

      # The field round the control, or the control alone with labelled_by:.
      # @api private
      def call
        return control if lone?

        render(field) { control }
      end

      # The control's attributes: its size, status, chosen and disabled
      # states, beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-loading"] = "" if loading
        attrs["data-has-value"] = "" if iso_value
        super(attrs.compact)
      end

      # The input's id.
      def input_id = @input_id ||= id.presence || poetry_instance_id("astryx-component-time-input")

      # The time as the hidden field posts it: HH:MM, or HH:MM:SS with seconds:.
      # @api private
      def iso_value = defined?(@iso_value) ? @iso_value : (@iso_value = iso(value, seconds:))

      # The earliest time, ISO.
      # @api private
      def iso_min = iso(min, seconds: true)

      # The latest time, ISO.
      # @api private
      def iso_max = iso(max, seconds: true)

      # h12 or h24: hour_format:, else the locale's clock.
      # @api private
      def resolved_hour_format = (hour_format || locale_hour_format).to_s

      # Whether the host's status is an error, which sets aria-invalid.
      # @api private
      def error_status? = status&.to_sym == :error

      # Whether the host's error has a message, which shows in place of the
      # refusal's own.
      # @api private
      def error_message? = error_status? && status_message.present? && !lone?

      # complete, blur-or-enter, or nil for the form layout's default.
      # @api private
      def entry_error_behavior_name = entry_error_behavior&.to_s&.dasherize

      # The ids that describe the input when nothing is refused.
      # @api private
      def described_by_ids
        own = lone? ? nil : field.control_attributes["aria-describedby"]
        [ own, described_by, ("#{input_id}-disabled-reason" if disabled_message?) ].compact_blank.join(" ")
      end

      # The placeholder while empty and not focused.
      # @api private
      def placeholder_text = placeholder.presence || say(:placeholder)

      # The placeholder while empty and focused: an example in the field's form.
      # @api private
      def hint_text = say(:"hint_#{resolved_hour_format}")

      # The day-period word before noon.
      # @api private
      def am_word = say(:am)

      # The day-period word from noon.
      # @api private
      def pm_word = say(:pm)

      # The refusal's message.
      # @api private
      def invalid_text = say(:invalid)

      # Whether the disabled field explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      private

      def lone? = labelled_by.present?

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: input_id, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant:, live_status:
        )
      end

      def control
        parts = [ disabled_message? ? tooltip_box : box, value_field, entry_error, alert_region, live_region, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The box: the clock, the input, the spinner, the clear button and the
      # status glyphs, 8px apart; with live_status: each status's glyph in a
      # template beside the host's.
      def box(extra = {})
        glyph = status_glyph(status, status_message) if status
        inner = safe_join([ clock, input_tag, spinner, clear_button, glyph, *glyph_templates, invalid_glyph ].compact)
        element_tag(:div, inner, **Poetry::Core::HTML::Attributes.merged(element_attributes(:box), extra).symbolize_keys)
      end

      # A disabled field with a reason: the box is the trigger of Poetry's
      # tooltip, above it, and the controller hands it the focus of the
      # input inside.
      def tooltip_box
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) { |wiring| box(trigger_wiring(wiring)) }
          disabled_message
        end
      end

      def trigger_wiring(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{it.to_s.dasherize}" }
        { "id" => wiring[:id] }.merge(data)
      end

      def clock
        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :clock)),
                    **element_attributes(:icon, { "aria-hidden" => "true" }))
      end

      def input_tag
        attrs = {
          "type" => "text", "value" => as_text(iso_value), "placeholder" => placeholder_text, "autocomplete" => "off",
          "autofocus" => (true if autofocus), "aria-busy" => ("true" if loading)
        }
        attrs.merge!("readonly" => true, "aria-disabled" => "true") if disabled
        attrs.merge!(control_attributes)
        element_tag(:input, **element_attributes(:input, attrs.compact))
      end

      # The id, the name and the description, and aria-invalid and
      # aria-required: the field's, or, alone, the box's own. The field's
      # seam never writes them here: this box's controller keeps them, for
      # the host's status and the refusal together.
      def control_attributes
        attrs = lone? ? { "id" => input_id, "aria-labelledby" => labelled_by } : field.control_attributes.except("data-#{FIELD}-target")
        attrs["aria-invalid"] = true if lone? && error_status?
        attrs["aria-required"] = true if lone? && required && !optional
        attrs["aria-describedby"] = described_by_ids.presence
        attrs
      end

      def spinner
        return unless loading

        element_tag(:span, render(Community::AstryxComponentSpinner::Component.new(size: :sm)),
                    **element_attributes(:spinner, { "aria-hidden" => "true" }))
      end

      def clear_button
        return if disabled || !clear

        attrs = element_attributes(:clear, { "type" => "button" }).symbolize_keys
        render(Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-xs", label: say(:clear, label:), **attrs)) do
          render(Poetry::Ui::Icon::Component.new(name: :x))
        end
      end

      # The host's status glyph inside the field: plain beside an attached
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

      # The refusal's glyph, shown by the root's state in place of the
      # host's; none for a detached status, which shows no glyph in the field.
      def invalid_glyph
        return if status_variant.to_sym == :detached

        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(:error))),
                    **element_attributes(:invalid_glyph, { "aria-hidden" => "true" }))
      end

      def value_field
        return if name.blank?

        element_tag(:input, **element_attributes(:value, { "type" => "hidden", "name" => name, "value" => iso_value.to_s }))
      end

      # The refusal's Invalid time, the field's status in the host's
      # placement, hidden until the controller shows it. Alone, the box has
      # no status of its own.
      def entry_error
        return if lone?

        inner = if status_variant.to_sym == :tooltip
          element_tag(:span, invalid_text, **element_attributes(:error_message))
        else
          render(Community::AstryxComponentFieldStatus::Component.new(type: :error, message: invalid_text, variant: status_variant.to_s))
        end
        element_tag(:div, inner, **element_attributes(:error, { "id" => "#{input_id}-entry-error", "hidden" => true }))
      end

      def alert_region
        element_tag(:span, "", **element_attributes(:alert, { "role" => "alert" }))
      end

      def live_region
        element_tag(:span, "", **element_attributes(:live, { "aria-live" => "polite", "aria-atomic" => "true" }))
      end

      def disabled_reason
        return unless disabled_message?

        content_tag(:span, disabled_message, id: "#{input_id}-disabled-reason", hidden: true)
      end

      # An ISO time, or nil: with seconds: the seconds are kept (00 when
      # absent), without them dropped.
      def iso(text, seconds:)
        match = ISO.match(text.to_s) or return
        hour, minute, second = match.captures.map { it&.to_i }
        return unless hour.between?(0, 23) && minute.between?(0, 59) && (second || 0).between?(0, 59)

        parts = [ hour, minute ]
        parts << (second || 0) if seconds
        parts.map { it.to_s.rjust(2, "0") }.join(":")
      end

      # The time in the field's form: "2:30 PM" or "14:30", with seconds
      # when the field shows them.
      def as_text(time)
        return "" unless time

        hour, minute, second = time.split(":").map(&:to_i)
        tail = seconds ? ":#{second.to_s.rjust(2, "0")}" : ""
        clock = ":#{minute.to_s.rjust(2, "0")}#{tail}"
        return "#{hour.to_s.rjust(2, "0")}#{clock}" if resolved_hour_format == "h24"

        "#{(hour % 12).zero? ? 12 : hour % 12}#{clock} #{hour < 12 ? am_word : pm_word}"
      end

      def locale_hour_format
        tag = I18n.locale.to_s.tr("_", "-")
        twelve = TWELVE_HOUR_REGIONS.include?(tag) || TWELVE_HOUR_LANGUAGES.include?(tag.split("-").first)
        twelve ? :h12 : :h24
      end

      def times_read
        { value:, min:, max: }.each do |key, text|
          errors.add(key, "is not an ISO time (\"14:30\" or \"14:30:45\"): #{text.inspect}") if text.present? && iso(text, seconds: true).nil?
        end
      end

      def say(key, **values)
        t("community.astryx_component_time_input.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end

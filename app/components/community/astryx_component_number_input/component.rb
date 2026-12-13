# frozen_string_literal: true

module Community
  module AstryxComponentNumberInput
    # A field for a number, typed as text. What is typed stays a draft until
    # Enter or blur commits it: a number outside min: and max: commits at
    # the bound, a pasted "1,234,567" reads as 1234567, and text that is no
    # number (or a fraction in an integer_only: field) stays as typed and is
    # refused: the edge turns to the error colour, the text to the muted
    # colour, the input to aria-invalid, and "Invalid number" shows as the
    # field's status in place of a warning or success the host set (an
    # error message the host set stays, and the refusal is still announced).
    #
    # ArrowUp and ArrowDown step by step: along the grid counted from min:,
    # stopping at the bounds; from an empty field the first step lands on
    # min: (or 0) going up and max: (or 0) going down. So does the wheel
    # over the focused input. steppers: puts a column of two chevron
    # buttons at the field's end, split by a rule, for a fine pointer only;
    # holding one repeats the step, faster as it goes, and commits once on
    # release. units: writes a muted unit at the end of the box;
    # value_format: writes the number in words at rest ("%{value} items")
    # and the plain number while the field is focused. clear: puts a clear
    # button at the end while a number is set.
    #
    # The start of the box holds start_icon:'s Lucide icon, or any other
    # content given to with_start_content (a string, or a block): a letter
    # that names an axis, a symbol. Either sits in the same 16px muted seat
    # and is hidden from assistive technology, as the original's start
    # icon is, so the label alone names the input.
    #
    # The label, description, marks, label tooltip and status are the
    # astryx-component-field item's. labelled_by: renders the box alone,
    # named by another element, for a control that composes this one.
    #
    # live_status: true is the field's status seam: the field and this box
    # render their status parts in <template>s (the box's glyph for each
    # status), and a host's script sets or clears the status by writing the
    # field's status and message values. The seam meets the refusal as the
    # original's entry-error report does: Invalid number takes the place of
    # a warning, a success or an error with no message, a host's error with
    # a message wins over it, and when either ends the other shows. This
    # box's controller keeps the input's aria-invalid and aria-describedby
    # for both.
    #
    # Adapted from Astryx's NumberInput (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/NumberInput/ (NumberInput.tsx, numberParser.ts,
    # numberInputCommit.ts) at v0.7.22, the field surface from
    # Field/inputStyles.stylex.ts and Field/InputClearButton.tsx, the status
    # glyph from hooks/useInputStatusIcon.tsx.
    #
    # @example A quantity with steppers, written in words at rest
    #   <%= astryx_component_number_input(id: "quantity", name: "quantity", label: "Quantity", value: 0,
    #                                     value_format: "%{value} items", steppers: true) %>
    #
    # @example A percentage between two bounds, with a clear button
    #   <%= astryx_component_number_input(id: "progress", name: "progress", label: "Progress", value: 75, min: 0, max: 100,
    #                                     units: "%", clear: true) %>
    #
    # @example An axis field that names itself with a letter, its label hidden
    #   <%= astryx_component_number_input(id: "x", name: "x", label: "Horizontal position", label_hidden: true, size: :sm,
    #                                     value: 56, wheel: false) { |field| field.with_start_content("X") } %>
    #
    # @example A status a host's script sets on the field's root
    #   <%= astryx_component_number_input(id: "seats", name: "seats", label: "Seats", min: 1, integer_only: true,
    #                                     live_status: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_number_input

      SIZES = %i[sm md lg].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      FIELD = Community::AstryxComponentField::Component::CONTROLLER
      # The original's stepper glyph, a chevron narrower than Lucide's.
      CHEVRON = "M7.5 9.75l4.5 4.5 4.5-4.5"

      # The original's English, the default of each lookup.
      ENGLISH = {
        invalid: "Invalid number", clear: "Clear %{label}", increment: "Increment %{label}",
        decrement: "Decrement %{label}", error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "value:, min:, max: and step: are numbers; name: posts the committed number from a hidden field, never the typed text.",
        "Listen for community--astryx-component-number-input:change (detail { value }, null when cleared) to act on a number.",
        "value_format: is a template holding %{value} (\"%{value} items\"); units: is a short unit shown at the box's end (\"%\").",
        "start_icon: takes a Lucide name; other start content (a letter, a symbol) is with_start_content(\"X\") or a block. " \
        "It is decorative and hidden from assistive technology: the label names the input, so never put a control there."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-number-input" do
            register
            value :number, from: :number_text
            value :min, from: :min_text, if: -> { min.present? }
            value :max, from: :max_text, if: -> { max.present? }
            value :step, from: :step_number
            value :integer_only
            value :value_format, if: -> { value_format.present? }
            value :clearable, from: :clear
            value :wheel
            value :disabled
            value :readonly
            value :invalid, from: :error_status?
            value :caller_message, from: :error_message?
            value :described_by, from: :described_by_ids
            value :locale, from: :locale_tag
            value :invalid_text, from: :invalid_text
            value :live, from: :live_status?
            action :morphed, on: "turbo:morph-element"
          end
          controller(FIELD) { target :edge, if: :live_status? }
        end
        on(:status) { controller(FIELD) { target :glyph, if: :live_status? } }
        on(:glyph_template) { controller(FIELD) { target :glyph_template } }
        on :box do
          controller :"community--astryx-component-number-input" do
            target :box
            action :press, on: :click
            action :reveal, on: :focusin, if: :disabled_message?
            action :conceal, on: :focusout, if: :disabled_message?
          end
        end
        on :input do
          controller :"community--astryx-component-number-input" do
            target :input
            action :typed, on: :input
            action :keydown, on: :keydown
            action :focused, on: :focus
            action :left, on: :blur
          end
        end
        %i[increment decrement].each do |direction|
          on direction do
            controller :"community--astryx-component-number-input" do
              target direction
              action :grip, on: :pointerdown
              action :release, on: :pointerup
              action :lose, on: :pointercancel
              action :lose, on: :lostpointercapture
              action :menu, on: :contextmenu
              action :tap, on: :click
            end
          end
        end
        on :value do
          controller(:"community--astryx-component-number-input") { target :value }
        end
        on :clear do
          controller :"community--astryx-component-number-input" do
            target :clear
            action :hold, on: :pointerdown
            action :clear, on: :click
          end
        end
        on :error do
          controller(:"community--astryx-component-number-input") { target :error }
        end
        on :alert do
          controller(:"community--astryx-component-number-input") { target :alert }
        end
      end

      option :id, :string, doc: "The input's DOM id: the label's for, and the start of every other id the field renders."
      option :label, :string, required: true,
                              doc: "The field's label, always rendered for assistive technology (with labelled_by:, only in the buttons' names)."
      option :labelled_by, :string,
             doc: "The id of the element that names the input: the box renders alone, with no label, description or status."
      option :described_by, :string, doc: "More ids that describe the input, after the field's own."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the field."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the input."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_icon, :symbol, format: :"icon-name", doc: "An icon before the label's text, by its Lucide name."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :name, :string, doc: "The form param the committed number posts under, from a hidden field; empty when none is set."
      option :value, ActiveModel::Type::Value.new, doc: "The number; nil leaves the field empty."
      option :placeholder, :string, doc: "The input's placeholder while empty."
      option :min, :float, doc: "The least number; a smaller entry commits at it."
      option :max, :float, doc: "The greatest number; a larger entry commits at it."
      option :step, :float, default: 1.0, doc: "What ArrowUp, ArrowDown, the wheel and the steppers add, on a grid from min:."
      option :integer_only, :boolean, default: false, doc: "Refuses a fraction and steps by whole numbers."
      option :units, :string, doc: "A unit written muted at the box's end (\"%\", \"GB\")."
      option :value_format, :string,
             doc: "The number at rest in words, a template holding %{value} (\"%{value} items\"); focused, the plain number."
      option :steppers, :boolean, default: false, doc: "Shows the column of increment and decrement buttons at the end, for a fine pointer."
      option :clear, :boolean, default: false, doc: "Shows a clear button at the field's end while a number is set."
      option :start_icon, :symbol, format: :"icon-name",
                                   doc: "An icon at the start of the box, by its Lucide name; with_start_content takes its place."
      option :wheel, :boolean, default: true, doc: "The wheel over the focused input steps the number."
      option :size, :symbol, default: :md, doc: "The field's height: sm 28px, md 32px, lg 36px."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field, which keeps its tab stop and reads only; the number does not post."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the field and the input's description."
      option :readonly, :boolean, default: false, doc: "Shows the number at full strength and posts it, but nothing edits or steps it."
      option :autofocus, :boolean, default: false, doc: "Focuses the input when the page loads."
      option :autocomplete, :string, doc: "The input's autocomplete attribute."
      option :status, :symbol, doc: "error, warning or success: the field's edge and the status message's tint."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the field with a glyph inside it; detached " \
                                            "floats it below; tooltip shows only the glyph, a button that shows the message."
      option :live_status, :boolean, default: false,
                                     doc: "The status can change in the browser: a host's script writes the field's status and " \
                                          "message values (astryx-component-field's live_status:); not with labelled_by:."

      renders_one :start_content,
                  doc: "Content at the start of the box in start_icon:'s place, a string (with_start_content(\"X\")) or a " \
                       "block: a letter that names an axis, a symbol. Decorative and hidden from assistive technology.",
                  renders: ->(text = nil, &block) { block ? block.call : text }

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :step, numericality: { greater_than: 0 }
      validate :value_reads

      part "astryx-component-number-input", "The control: the field box, the hidden value and the refusal's status, inside the field's column",
           states: {
             "data-size" => { condition: "always - the field's height", values: SIZES.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-readonly" => "set when readonly: is",
             "data-steppers" => "set when steppers: is",
             "data-has-value" => "a number is set (the controller flips it)",
             "data-rejected" => "the typed text is refused (the controller sets it)",
             "data-own-error" => "the refusal shows its own Invalid number status (the controller sets it)"
           }
      part "astryx-component-number-input-box", "The bordered field: the icon, the input, the units, the clear button, the glyphs and the steppers"
      part "astryx-component-number-input-icon", "The start: start_icon:'s icon or with_start_content's content, aria-hidden"
      part "astryx-component-number-input-input", "The text input, a spinbutton"
      part "astryx-component-number-input-units", "The units at the box's end"
      part "astryx-component-number-input-clear", "The clear button, shown while a number is set"
      part "astryx-component-number-input-status", "The host's status glyph (a button with the tooltip variant)"
      part "astryx-component-number-input-invalid-glyph", "The refusal's error glyph, shown in place of the host's"
      part "astryx-component-number-input-steppers", "The stepper column at the box's end"
      part "astryx-component-number-input-increment", "The increment button, aria-disabled at the greatest number or while disabled or read only"
      part "astryx-component-number-input-decrement", "The decrement button, aria-disabled at the least number or while disabled or read only"
      part "astryx-component-number-input-value", "The hidden field posting the committed number under name:"
      part "astryx-component-number-input-error", "The refusal's Invalid number status, hidden until the controller shows it"
      part "astryx-component-number-input-error-message", "With the tooltip variant, the refusal's message for assistive technology only"
      part "astryx-component-number-input-alert", "The alert region that announces a refusal"
      part "astryx-component-number-input-glyph-template", "With live_status: the status glyph of one status, which the field's " \
                                                           "controller stamps in the glyph's place",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) },
                     "data-plain" => "the tooltip variant's glyph for a status with no message" }

      # The field round the control, or the control alone with labelled_by:.
      # @api private
      def call
        return control if lone?

        render(field) { control }
      end

      # The control's attributes: its size, status, steppers and states,
      # beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-readonly"] = "" if readonly
        attrs["data-steppers"] = "" if steppers
        attrs["data-has-value"] = "" unless number.nil?
        super(attrs.compact)
      end

      # The input's id.
      def input_id = @input_id ||= id.presence || poetry_instance_id("astryx-component-number-input")

      # The number as the hidden field posts it, "" for none.
      # @api private
      def number_text = as_text(number)

      # The least number, as text.
      # @api private
      def min_text = as_text(min)

      # The greatest number, as text.
      # @api private
      def max_text = as_text(max)

      # The step as a number the controller reads.
      # @api private
      def step_number = as_text(step)

      # Whether the host's status is an error, which sets aria-invalid.
      # @api private
      def error_status? = status&.to_sym == :error

      # Whether the host's error has a message, which shows in place of the
      # refusal's own.
      # @api private
      def error_message? = error_status? && status_message.present? && !lone?

      # The ids that describe the input when nothing is refused.
      # @api private
      def described_by_ids
        own = lone? ? nil : field.control_attributes["aria-describedby"]
        [ own, described_by, ("#{input_id}-units" if units.present?),
          ("#{input_id}-disabled-reason" if disabled_message?) ].compact_blank.join(" ")
      end

      # The locale the typed text is read in.
      # @api private
      def locale_tag = I18n.locale.to_s.tr("_", "-")

      # The refusal's message.
      # @api private
      def invalid_text = say(:invalid)

      # Whether the disabled field explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      # Whether the field's status seam is on: never for the box alone.
      # @api private
      def live_status? = live_status && !lone?

      private

      def lone? = labelled_by.present?

      # The value as a number, or nil.
      def number
        return @number if defined?(@number)

        @number = value.blank? ? nil : Float(value.to_s, exception: false)
      end

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: input_id, label:, label_hidden:, description:, required:, optional:, label_icon:, label_tooltip:, disabled:,
          status:, status_message:, status_variant:, live_status: live_status?
        )
      end

      def control
        parts = [ disabled_message? ? tooltip_box : box, value_field, entry_error, alert_region, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # The box: the icon, the input, the units, the clear button and the
      # status glyphs 8px apart, then the stepper column; with live_status:
      # each status's glyph in a template beside the host's.
      def box(extra = {})
        glyph = status_glyph(status, status_message) if status
        inner = safe_join([ icon, input_tag, units_tag, clear_button, glyph, *glyph_templates, invalid_glyph, stepper_column ].compact)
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

      # The start: the host's content, else the Lucide icon. Decorative
      # either way, as the original's start icon is: the label names the
      # input.
      def icon
        glyph = start_content.to_s.presence if start_content?
        glyph ||= render(Poetry::Ui::Icon::Component.new(name: start_icon)) if start_icon
        return unless glyph

        element_tag(:span, glyph, **element_attributes(:icon, { "aria-hidden" => "true" }))
      end

      def input_tag
        attrs = {
          "type" => "text", "role" => "spinbutton", "value" => shown_text, "placeholder" => placeholder,
          "inputmode" => integer_only ? "numeric" : "decimal", "autocomplete" => autocomplete,
          "autofocus" => (true if autofocus), "aria-valuemin" => (min_text if min), "aria-valuemax" => (max_text if max),
          "aria-valuenow" => (number_text unless number.nil?), "aria-valuetext" => (shown_text if formatted?)
        }
        attrs["readonly"] = true if disabled || readonly
        attrs["aria-disabled"] = "true" if disabled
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

      def units_tag
        return if units.blank?

        element_tag(:span, units, **element_attributes(:units, { "id" => "#{input_id}-units" }))
      end

      def clear_button
        return if disabled || readonly || !clear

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
        return [] unless live_status? && status_variant.to_sym != :detached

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

      # The two stepper buttons, out of the tab order (the arrows step from
      # the input), increment over decrement.
      def stepper_column
        return unless steppers

        buttons = %i[increment decrement].map { stepper(it) }
        element_tag(:div, safe_join(buttons), **element_attributes(:steppers))
      end

      def stepper(direction)
        attrs = { "type" => "button", "tabindex" => "-1", "aria-label" => say(direction, label:) }
        attrs["aria-disabled"] = "true" if disabled || readonly || at_bound?(direction)
        path = element_tag(:path, "", d: CHEVRON)
        glyph = element_tag(:svg, path, xmlns: "http://www.w3.org/2000/svg", viewBox: "0 0 24 24", fill: "none", stroke: "currentColor",
                                        "stroke-width": "1.5", "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true")
        element_tag(:button, glyph, **element_attributes(direction, attrs))
      end

      # Whether the number sits on the bound a direction moves toward.
      def at_bound?(direction)
        return false if number.nil?

        direction == :increment ? max.present? && number >= max : min.present? && number <= min
      end

      def value_field
        return if name.blank? || disabled

        element_tag(:input, **element_attributes(:value, { "type" => "hidden", "name" => name, "value" => number_text }))
      end

      # The refusal's Invalid number, the field's status in the host's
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

      def disabled_reason
        return unless disabled_message?

        content_tag(:span, disabled_message, id: "#{input_id}-disabled-reason", hidden: true)
      end

      def formatted? = value_format.present? && !number.nil?

      # The text at rest: the template filled, or the plain number.
      def shown_text
        return number_text unless formatted?

        value_format.gsub("%{value}", number_text) # rubocop:disable Style/FormatStringToken
      end

      # A number as the browser writes it: 5, not 5.0.
      def as_text(numeric)
        return "" if numeric.nil?

        float = Float(numeric)
        float.finite? && float == float.truncate && float.abs < 1e21 ? float.to_i.to_s : float.to_s
      end

      def value_reads
        errors.add(:value, "is not a number: #{value.inspect}") if value.present? && number.nil?
      end

      def say(key, **values)
        t("community.astryx_component_number_input.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end

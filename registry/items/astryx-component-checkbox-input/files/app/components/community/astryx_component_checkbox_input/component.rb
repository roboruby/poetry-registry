# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentCheckboxInput
    # A single on/off choice: a 24px box (20px at size: :sm) beside its
    # label, with a description under the label and a status message under
    # the row. The box is Poetry's checkbox, a button[role=checkbox] that
    # carries the state in aria-checked ("mixed" when checked: is
    # :indeterminate) and, with name:, a hidden checkbox and Rails' hidden
    # unchecked value that submit it: "1" and "0", or value: and
    # unchecked_value: where the form wants others. With unchecked_value: nil
    # an unchecked box posts nothing, so boxes sharing a name: "topics[]"
    # post one topics[] entry for each checked box. The label points at it,
    # and a click on the description toggles it too. labelled_by: names the
    # checkbox by another element's id and renders no label or description
    # column: the box alone, for a row whose own label does that.
    #
    # Unchecked, the box is the page's background inside a strong edge;
    # checked or indeterminate, it fills with the primary colour and shows
    # the original's check or a 2px bar. Hovering the row tints it, pressing
    # it darkens it, and keyboard focus draws a 2px ring 3px out.
    #
    # disabled: dims the box to half and the label to the disabled text
    # colour, keeps the checkbox focusable through aria-disabled, stops it
    # toggling and withholds name:, so it submits nothing. With
    # disabled_message: the row shows that message in a tooltip above the
    # box on hover and on keyboard focus, and the checkbox's
    # aria-describedby names a hidden copy of it. read_only: keeps full
    # strength, sets aria-readonly and refuses every toggle; loading: puts a
    # spinner over the box, sets aria-busy and refuses every toggle too.
    # required: and optional: add the field item's "∙ Required" or
    # "∙ Optional" mark after the label (optional wins), which hides inside
    # a form layout whose default is the same. status: with status_message:
    # shows the field status item detached under the row; an error sets
    # aria-invalid. The description and the status message describe the
    # checkbox. width: sizes the whole field.
    #
    # live_status: true is the field's status seam: the item renders each
    # status's message box in a <template> and carries the field's
    # controller, so a host's script sets or clears the status by writing the
    # root's status and message values
    # (data-community--astryx-component-field-status-value and
    # -message-value). The message box is then stamped or removed, an error
    # sets or clears aria-invalid on the checkbox, and its aria-describedby
    # names the message right after the description. It needs the field form,
    # so it is ignored with labelled_by:.
    #
    # Adapted from Astryx's CheckboxInput (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/CheckboxInput/CheckboxInput.tsx at v0.7.22, the box
    # from Indicator/CheckboxIndicator.tsx and the label from
    # Field/FieldLabel.tsx.
    #
    # @example A setting, checked, with a description
    #   <%= astryx_component_checkbox_input(label: "Subscribe", description: "Receive weekly updates", checked: true, name: "subscribed") %>
    #
    # @example A group that posts topics[]=value for each checked box
    #   <%= astryx_component_checkbox_input(label: "Design", name: "topics[]", value: "design", unchecked_value: nil, checked: true) %>
    #   <%= astryx_component_checkbox_input(label: "Research", name: "topics[]", value: "research", unchecked_value: nil) %>
    #
    # @example A select-all box over a partial selection
    #   <%= astryx_component_checkbox_input(label: "Select all notifications", checked: :indeterminate) %>
    #
    # @example Disabled, with the reason in a tooltip
    #   <%= astryx_component_checkbox_input(label: "Accept terms", checked: true, disabled: true, disabled_message: "Terms are managed by your administrator") %>
    #
    # @example A status a host's script sets
    #   <%= astryx_component_checkbox_input(id: "terms", label: "I accept the terms", name: "terms", live_status: true) %>
    #
    # @example An error under the row
    #   <%= astryx_component_checkbox_input(label: "I accept the terms", name: "terms", required: true, status: :error, status_message: "You must accept the terms to continue") %>
    class Component < Poetry::Core::Component
      helper :astryx_component_checkbox_input

      SIZES = %i[sm md].freeze
      STATUSES = %i[error warning success].freeze
      # A width the field takes as written: a number with one of these units.
      WIDTH = /\A\d+(\.\d+)?(px|rem|em|%|ch|vw)\z/
      # The marks' English, the field item's default for the same lookups.
      # The field's controller, which stamps a live status.
      FIELD = :"community--astryx-component-field"
      ENGLISH = { required: "Required", optional: "Optional" }.freeze

      AGENT_RULES = [
        "label: is always required; label_hidden: true keeps it for assistive technology only, where the row around the box names it.",
        "checked: is true, false or :indeterminate (a select-all box over a partial selection); no gesture produces :indeterminate.",
        "Give it name: to submit it with a form: Rails' \"1\" when checked and \"0\" when not, or value: and unchecked_value:. A disabled checkbox submits nothing.",
        "A group that posts name[]=value takes name: \"name[]\", a value: on each box and unchecked_value: nil.",
        "Explain a disabled checkbox with disabled_message:, never by wrapping it in a tooltip.",
        "A setting that takes effect at once is a switch, not a checkbox."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-checkbox-input" do
            register
          end
        end
        on :root do
          controller FIELD do
            register if: :live?
            value :status, from: :status_name, if: :live?
            value :message, from: :message_text, if: :live?
            action :morphed, on: "turbo:morph-element", if: :live?
          end
          controller :"community--astryx-component-checkbox-input" do
            value :live, from: :live?
          end
        end
        on(:status_template) { controller(FIELD) { target :status_template } }
        on :description do
          controller :"community--astryx-component-checkbox-input" do
            action :forward, on: :click
          end
        end
      end

      option :label, :string, required: true, doc: "The label's text, always rendered for assistive technology (not with labelled_by:)."
      option :checked, ActiveModel::Type::Value.new, default: false, doc: "true, false or :indeterminate."
      option :id, :string, doc: "The checkbox's DOM id, which the label points at; the description's and status's ids start with it."
      option :name, :string, doc: "The form name: the checkbox then submits value: when checked and unchecked_value: when not."
      option :value, :string, default: "1", doc: "What the checkbox submits when checked."
      option :unchecked_value, :string, default: "0",
                                        doc: "What it submits when not; nil submits nothing, the checkbox-array idiom (name: \"topics[]\")."
      option :labelled_by, :string,
             doc: "The id of the element that names the checkbox: no label or description column renders, and the box is as with label_hidden:."
      option :description, :string, doc: "Help text under the label, which also describes the checkbox."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the box and the label, stops toggling and withholds name:; the checkbox stays focusable."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the box on hover and on keyboard focus."
      option :read_only, :boolean, default: false, doc: "Shows the state at full strength and refuses every toggle."
      option :loading, :boolean, default: false, doc: "Puts a spinner over the box and refuses every toggle."
      option :required, :boolean, default: false, doc: "Adds the \"∙ Required\" mark and sets aria-required."
      option :optional, :boolean, default: false, doc: "Adds the \"∙ Optional\" mark; it wins over required:."
      option :size, :symbol, default: :md, doc: "md (a 24px box) or sm (20px)."
      option :label_icon, :symbol, format: :"icon-name", doc: "An icon before the label's text, by its Lucide name."
      option :status, :symbol, doc: "error, warning or success; error sets aria-invalid on the checkbox."
      option :status_message, :string, doc: "The status's message, shown in a tinted box under the row."
      option :live_status, :boolean, default: false,
                                    doc: "The status can change in the browser: a host's script writes the root's status and message values " \
                                         "(astryx-component-field's live_status:); not with labelled_by:."
      option :width, ActiveModel::Type::Value.new,
             doc: "The whole field's width: a number of pixels, or a number with px, rem, em, %, ch or vw (\"100%\")."
      option :checkbox_attributes, ActiveModel::Type::Value.new,
             doc: "HTML attributes for the checkbox itself, such as a Stimulus target, merged under the item's own."

      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true

      part "astryx-component-checkbox-input", "The root: the row, the status under it and the disabled message's hidden copy",
           states: {
             "data-size" => { condition: "always - the box's size", values: SIZES.map(&:to_s) },
             "data-disabled" => { condition: "set when disabled: is", values: %w[true] },
             "data-read-only" => { condition: "set when read_only: is", values: %w[true] },
             "data-loading" => { condition: "set when loading: is", values: %w[true] },
             "data-label-hidden" => { condition: "set when label_hidden: is", values: %w[true] },
             "data-astryx-component-checkbox-input-width" => "set when width: is: the name its <style> block is scoped to"
           },
           vars: {
             "--astryx-component-checkbox-input-edge" => "The unchecked box's edge, the foreground at 45% over the background"
           }
      part "astryx-component-checkbox-input-row", "The box and the label column side by side, with the class " \
                                                   "astryx-component-checkbox-input-row; with a disabled message it is " \
                                                   "the tooltip's trigger and takes its slot (tooltip-trigger)"
      part "astryx-component-checkbox-input-box", "Holds Poetry's checkbox and its hidden inputs, the marks and the spinner"
      part "astryx-component-checkbox-input-marks", "The original's check and bar over the box, shown from the checkbox's state"
      part "astryx-component-checkbox-input-spinner", "While loading, the spinner over the box"
      part "astryx-component-checkbox-input-text", "The label column: the label and the description under it"
      part "astryx-component-checkbox-input-label", "The label pointing at the checkbox: an icon, the text and the field item's mark"
      part "astryx-component-checkbox-input-description", "The description; a click on it toggles the checkbox"
      part "astryx-component-checkbox-input-status-template", "With live_status: the message box of one status, which the field's controller stamps",
           states: { "data-status" => { condition: "always - the status it holds", values: STATUSES.map(&:to_s) } }
      part "astryx-component-checkbox-input-reason", "The disabled message's hidden copy, named by the checkbox's aria-describedby"

      # The row, the status under it and the disabled message's copy, after
      # the width's <style> block.
      # @api private
      def call
        element_tag(:div, safe_join([ width_style, body, status_box, *status_templates, reason_tag ].compact), **root_attributes)
      end

      # The root's attributes: its size and states as data the stylesheet
      # and the controller read.
      def root_attributes
        attrs = { "data-size" => size.to_s }
        attrs["data-disabled"] = "true" if disabled
        attrs["data-read-only"] = "true" if read_only
        attrs["data-loading"] = "true" if loading
        attrs["data-label-hidden"] = "true" if label_hidden || labelled_by.present?
        attrs["data-astryx-component-checkbox-input-width"] = width_scope if width_value
        super(attrs)
      end

      # The status the field's controller starts from, "" without one.
      def status_name = status.to_s

      # The status's message, "" without a status.
      def message_text = status.present? ? status_message.to_s : ""

      # Whether a host's script sets the status: the field form only.
      def live? = live_status && labelled_by.blank?

      # The checkbox's id, the label's for.
      def control_id = @control_id ||= id.presence || poetry_instance_id("astryx-component-checkbox-input")

      # The description's id.
      def description_id = "#{control_id}-description"

      # The status message's id.
      def status_id = "#{control_id}-status"

      # The disabled message's id.
      def reason_id = "#{control_id}-reason"

      private

      # The tooltip's own focus and blur actions move to focusin and
      # focusout, so focus on the checkbox inside the row opens it.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze
      private_constant :FOCUS_ACTIONS

      # The row, inside Poetry's tooltip when a disabled checkbox says why:
      # hover or focus anywhere on the row opens it above the box.
      def body
        return row unless tooltip?

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200,
                                                  content_class: css(:bubble))) do |tip|
          tip.with_trigger(compose: true) { |wiring| row(wiring) }
          disabled_message
        end
      end

      # The box and the label column. As the tooltip's trigger the row takes
      # its slot, its id and its handlers, and hands its anchor to the
      # checkbox, so the bubble sits above the box.
      def row(wiring = nil)
        own = element_attributes(:row)
        anchor = false
        if wiring
          wiring = wiring.deep_dup
          data = wiring[:data]
          anchor = data.delete(:"poetry--core--popper-target").present?
          data[:action] = data[:action].to_s.gsub(Regexp.union(FOCUS_ACTIONS.keys), FOCUS_ACTIONS)
          own = own.except("data-slot")
        end
        attrs = Poetry::Core::HTML::Attributes.merged(own, wiring).symbolize_keys
        element_tag(:div, safe_join([ box(anchor:), (text_column unless labelled_by.present?) ].compact), **attrs)
      end

      # Poetry's checkbox, the marks over it and, while loading, the spinner.
      def box(anchor:)
        parts = [ checkbox(anchor:), marks, (spinner if loading) ]
        element_tag(:span, safe_join(parts.compact), **element_attributes(:box))
      end

      # Poetry's checkbox. A disabled one stays focusable: aria-disabled
      # stops Poetry's toggle, and it has no name, so it submits nothing.
      def checkbox(anchor:)
        own = {
          "aria-describedby" => described_by, "aria-invalid" => ("true" if error?),
          "aria-disabled" => ("true" if disabled), "aria-readonly" => ("true" if read_only),
          "aria-busy" => ("true" if loading)
        }.compact
        own["aria-labelledby"] = labelled_by if labelled_by.present?
        own["data-poetry--core--popper-target"] = "anchor" if anchor
        attrs = Poetry::Core::HTML::Attributes.merged(checkbox_attributes || {}, own).symbolize_keys.except(:id)
        render(Poetry::Ui::Checkbox::Component.new(id: control_id, checked: state, name: (name unless disabled),
                                                   value:, unchecked_value:, required: required && !optional, **attrs))
      end

      # The original's check (a 10-unit path at a 1.5 stroke) and its bar,
      # each shown by the stylesheet from the checkbox's live state.
      def marks
        check = content_tag(:svg, tag.path(d: "M8.5 2.5L4 7.5L1.5 5", stroke: "currentColor", "stroke-width": "1.5",
                                           fill: "none", "stroke-linecap": "round", "stroke-linejoin": "round"),
                            viewBox: "0 0 10 10", focusable: "false")
        element_tag(:span, safe_join([ check, tag.span ]), **element_attributes(:marks, { "aria-hidden" => "true" }))
      end

      def spinner
        element_tag(:span, render(Community::AstryxComponentSpinner::Component.new(size: :sm, shade: :inherit)),
                    **element_attributes(:spinner))
      end

      def text_column
        element_tag(:div, safe_join([ label_tag, description_tag ].compact), **element_attributes(:text))
      end

      def label_tag
        attrs = element_attributes(:label).symbolize_keys
        render(Poetry::Ui::Label::Component.new(for_id: control_id, **attrs).with_content(label_content))
      end

      # The icon, the text and the mark.
      def label_content
        icon = render(Poetry::Ui::Icon::Component.new(name: label_icon)) if label_icon
        safe_join([ icon, label, mark ].compact)
      end

      # The field item's mark, in its markup, so its look and its form
      # layout rules apply: optional wins over required.
      def mark
        kind = if optional then :optional
        elsif required then :required
        end
        return unless kind

        dot = content_tag(:span, " ∙ ", "aria-hidden": "true")
        content_tag(:span, safe_join([ dot, say(kind) ]), "data-slot": "astryx-component-field-mark", "data-mark": kind.to_s)
      end

      def description_tag
        return if description.blank?

        element_tag(:span, description, **element_attributes(:description, { "id" => description_id }))
      end

      def status_box
        return unless message?

        render(Community::AstryxComponentFieldStatus::Component.new(type: status, message: status_message,
                                                                    variant: :detached, id: status_id))
      end

      # The disabled message for assistive technology, which the checkbox's
      # aria-describedby names from the first render.
      # With live_status: each status's message box, behind the box's place.
      # Its words are the status's name until the controller writes the
      # host's message in.
      def status_templates
        return [] unless live?

        STATUSES.map do |type|
          model = render(Community::AstryxComponentFieldStatus::Component.new(type:, message: type.to_s, variant: :detached, id: status_id))
          element_tag(:template, model, **element_attributes(:status_template, { "data-status" => type.to_s }))
        end
      end

      def reason_tag
        return unless tooltip?

        element_tag(:span, disabled_message, **element_attributes(:reason, { "id" => reason_id, "hidden" => true }))
      end

      def described_by
        ids = [ (description_id if description.present?), (status_id if message?), (reason_id if tooltip?) ]
        ids.compact.join(" ").presence
      end

      # checked: as true, false or :indeterminate.
      def state
        return :indeterminate if checked.to_s == "indeterminate"

        ActiveModel::Type::Boolean.new.cast(checked) || false
      end

      def tooltip? = disabled && disabled_message.present?
      def error? = status&.to_sym == :error
      def message? = status.present? && status_message.present?

      # The width's <style> block, scoped to the root. The value is a number
      # and a unit from a fixed list, so nothing a caller passes can close
      # the rule or the element.
      def width_style
        return unless width_value

        sheet = "[data-astryx-component-checkbox-input-width=\"#{width_scope}\"] { width: #{width_value}; }"
        element_tag(:style, sheet.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- a number and a listed unit
      end

      # Named for the value, so two fields of one width share one name.
      def width_scope = @width_scope ||= Digest::SHA256.hexdigest(width_value)[0, 12]

      # width: as CSS: a number of pixels, or a number with a listed unit.
      def width_value
        return @width_value if defined?(@width_value)

        @width_value = case width
        when nil then nil
        when Numeric then pixels(width)
        else
          written = width.to_s.strip
          written.match?(WIDTH) ? written : refuse("width: #{width.inspect[0, 40]} is not a number or a number with px, rem, em, %, ch or vw")
        end
      end

      # A finite number of zero or more as CSS pixels.
      def pixels(value)
        return refuse("width: #{value.inspect} is not a finite number of zero or more") unless value.real? && value.to_f.finite? && !value.negative?

        "#{value.is_a?(Integer) ? value : value.to_f.to_s.delete_suffix(".0")}px"
      end

      # Raises in development and test; logs elsewhere and leaves the width
      # unset.
      def refuse(message)
        message = "astryx_component_checkbox_input #{message}"
        raise ArgumentError, message if strict_passthrough?

        log_misuse(message)
        nil
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has
      # no request or session to keep one in (a broadcast rendered in a
      # job).
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end

      def say(key)
        t("community.astryx_component_field.#{key}", default: ENGLISH.fetch(key))
      end
    end
  end
end

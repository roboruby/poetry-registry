# frozen_string_literal: true

require "digest"

module Community
  module AstryxComponentSwitch
    # An on/off control whose change applies at once: a 40x24 track (32x20 at
    # size: :sm) beside its label, with a description under the label and a
    # status message under the row. The track is Poetry's switch, a
    # button[role=switch] that carries the state in aria-checked and, with
    # name:, a hidden checkbox and Rails' hidden unchecked value that submit
    # it: "1" and "0", or value: and unchecked_value: where the form wants
    # others. The label points at it, and a click on the description toggles
    # it too. The change fires a real change event on the hidden input and
    # the poetry:switch:change event on the button, so a host posts the form
    # or listens for either.
    #
    # Off, the track is the foreground at 20%; on, it is the primary colour.
    # The thumb is the page's background, 14px off and 16px on (16 and 20px
    # at md), as far from the track's end as from its top and bottom, and it
    # slides and grows over 175ms (at once under reduced motion, mirrored
    # right to left). Hovering the row tints the track, pressing it adds a
    # 10% overlay, and keyboard focus draws a 2px ring 3px out.
    #
    # disabled: dims the track and the label, keeps the switch focusable
    # through aria-disabled, stops it toggling and withholds name:, so it
    # submits nothing. With disabled_message: the row shows that message in a
    # tooltip above the switch on hover and on keyboard focus, and the
    # switch's aria-describedby names a hidden copy of it. loading: draws a
    # spinner in the thumb, sets aria-busy, says "Loading" to assistive
    # technology and refuses every toggle. required: and optional: add the
    # field item's "∙ Required" or "∙ Optional" mark after the label
    # (optional wins; it hides inside a form layout whose default is the
    # same, and required: still sets aria-required). label_icon: puts a
    # Lucide icon before the label and label_tooltip: an info tip after it.
    # label_position: :start puts the label before the switch, and
    # label_spacing: :spread pushes the two to opposite ends of the field.
    # status: with status_message: shows the field status item detached under
    # the row; an error sets aria-invalid. The description and the message
    # describe the switch. width: sizes the whole field.
    #
    # Adapted from Astryx's Switch (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx,
    # packages/core/src/Switch/Switch.tsx at v0.7.22.
    #
    # @example A setting, on
    #   <%= astryx_component_switch(label: "Enable notifications", checked: true, name: "notifications") %>
    #
    # @example A description under the label
    #   <%= astryx_component_switch(label: "Dark mode", description: "Switch to a darker color scheme.") %>
    #
    # @example A settings row, the label first and the switch at the far end
    #   <%= astryx_component_switch(label: "Auto-save", label_position: :start, label_spacing: :spread, width: "100%") %>
    #
    # @example Disabled, with the reason in a tooltip
    #   <%= astryx_component_switch(label: "Enable notifications", disabled: true, disabled_message: "Notifications are turned off org-wide") %>
    #
    # @example An error under the row
    #   <%= astryx_component_switch(label: "Accept terms and conditions", required: true, status: :error, status_message: "You must accept the terms to continue") %>
    class Component < Poetry::Core::Component
      helper :astryx_component_switch

      SIZES = %i[sm md].freeze
      STATUSES = %i[error warning success].freeze
      LABEL_POSITIONS = %i[start end].freeze
      LABEL_SPACINGS = %i[hug spread].freeze
      # A width the field takes as written: a number with one of these units.
      WIDTH = /\A\d+(\.\d+)?(px|rem|em|%|ch|vw)\z/
      # The words' English, the originals' for the same lookups.
      ENGLISH = { required: "Required", optional: "Optional", label_tooltip: "About %{label}", loading: "Loading" }.freeze

      AGENT_RULES = [
        "label: is always required; label_hidden: true keeps it for assistive technology only, where the row around the switch names it.",
        "Give it name: to submit it with a form: Rails' \"1\" when on and \"0\" when off, or value: and unchecked_value:. A disabled switch submits nothing.",
        "A change applies at once: post the form from the change event, or listen for poetry:switch:change. A choice that waits for a Save button is a checkbox.",
        "Explain a disabled switch with disabled_message:, never by wrapping it in a tooltip.",
        "A busy switch takes loading: true and refuses every toggle until the host renders it again."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--astryx-component-switch" do
            register
          end
        end
        on :description do
          controller :"community--astryx-component-switch" do
            action :forward, on: :click
          end
        end
      end

      option :label, :string, required: true, doc: "The label's text, always rendered for assistive technology."
      option :checked, :boolean, default: false, doc: "Whether the switch is on."
      option :id, :string, doc: "The switch's DOM id, which the label points at; the description's and status's ids start with it."
      option :name, :string, doc: "The form name: the switch then submits value: when on and unchecked_value: when off."
      option :value, :string, default: "1", doc: "What the switch submits when on."
      option :unchecked_value, :string, default: "0", doc: "What it submits when off; nil submits nothing."
      option :description, :string, doc: "Help text under the label, which also describes the switch."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :label_position, :symbol, default: :end, doc: "start puts the label before the switch, end after it."
      option :label_spacing, :symbol, default: :hug, doc: "hug keeps the label beside the switch; spread pushes them to opposite ends of the field."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the switch and the label, stops toggling and withholds name:; the switch stays focusable."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the switch on hover and on keyboard focus."
      option :loading, :boolean, default: false, doc: "Draws a spinner in the thumb and refuses every toggle."
      option :required, :boolean, default: false, doc: "Adds the \"∙ Required\" mark and sets aria-required."
      option :optional, :boolean, default: false, doc: "Adds the \"∙ Optional\" mark; it wins over required:."
      option :size, :symbol, default: :md, doc: "md (a 40x24 track) or sm (32x20)."
      option :label_icon, :symbol, format: :"icon-name", doc: "An icon before the label's text, by its Lucide name."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label, named \"About <label>\"."
      option :status, :symbol, doc: "error, warning or success; error sets aria-invalid on the switch."
      option :status_message, :string, doc: "The status's message, shown in a tinted box under the row."
      option :width, ActiveModel::Type::Value.new,
             doc: "The whole field's width: a number of pixels, or a number with px, rem, em, %, ch or vw (\"100%\")."
      option :labelled_by, :string, doc: "The id of the element that names the switch: no label or description column renders."
      option :switch_attributes, ActiveModel::Type::Value.new,
             doc: "HTML attributes for the switch itself, such as a Stimulus action, merged under the item's own."

      validates :size, inclusion: { in: SIZES }
      validates :label_position, inclusion: { in: LABEL_POSITIONS }
      validates :label_spacing, inclusion: { in: LABEL_SPACINGS }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true

      part "astryx-component-switch", "The root: the row, the status under it and the disabled message's hidden copy",
           states: {
             "data-size" => { condition: "always - the track's size", values: SIZES.map(&:to_s) },
             "data-label-position" => { condition: "always", values: LABEL_POSITIONS.map(&:to_s) },
             "data-label-spacing" => { condition: "always", values: LABEL_SPACINGS.map(&:to_s) },
             "data-disabled" => { condition: "set when disabled: is", values: %w[true] },
             "data-loading" => { condition: "set when loading: is", values: %w[true] },
             "data-label-hidden" => { condition: "set when label_hidden: is", values: %w[true] },
             "data-astryx-component-switch-width" => "set when width: is: the name its <style> block is scoped to"
           },
           vars: {
             "--astryx-component-switch-off" => "The off track's fill, the foreground at 20%"
           }
      part "astryx-component-switch-row", "The switch and the label column side by side, with the class " \
                                          "astryx-component-switch-row; with a disabled message it is " \
                                          "the tooltip's trigger and takes its slot (tooltip-trigger)"
      part "astryx-component-switch-box", "Holds Poetry's switch and its hidden inputs and the loading spinner"
      part "astryx-component-switch-spinner", "While loading, the spinner over the thumb"
      part "astryx-component-switch-status", "While loading, the visually hidden \"Loading\" announcement"
      part "astryx-component-switch-text", "The label column: the label row and the description under it"
      part "astryx-component-switch-label-row", "The label and its info tip"
      part "astryx-component-switch-label", "The label pointing at the switch: an icon, the text and the field item's mark"
      part "astryx-component-switch-description", "The description; a click on it toggles the switch"
      part "astryx-component-switch-reason", "The disabled message's hidden copy, named by the switch's aria-describedby"

      # The row, the status under it and the disabled message's copy, after
      # the width's <style> block.
      # @api private
      def call
        element_tag(:div, safe_join([ width_style, body, status_box, reason_tag ].compact), **root_attributes)
      end

      # The root's attributes: its size and states as data the stylesheet
      # and the controller read.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-label-position" => label_position.to_s,
                  "data-label-spacing" => label_spacing.to_s }
        attrs["data-disabled"] = "true" if disabled
        attrs["data-loading"] = "true" if loading
        attrs["data-label-hidden"] = "true" if label_hidden || labelled_by.present?
        attrs["data-astryx-component-switch-width"] = width_scope if width_value
        super(attrs)
      end

      # The switch's id, the label's for.
      def control_id = @control_id ||= id.presence || poetry_instance_id("astryx-component-switch")

      # The description's id.
      def description_id = "#{control_id}-description"

      # The status message's id.
      def status_id = "#{control_id}-status"

      # The disabled message's id.
      def reason_id = "#{control_id}-reason"

      private

      # The tooltip's own focus and blur actions move to focusin and
      # focusout, so focus on the switch inside the row opens it.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze
      private_constant :FOCUS_ACTIONS

      # The row, inside Poetry's tooltip when a disabled switch says why:
      # hover or focus anywhere on the row opens it above the switch.
      def body
        return row unless tooltip?

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200,
                                                  content_class: css(:bubble))) do |tip|
          tip.with_trigger(compose: true) { |wiring| row(wiring) }
          disabled_message
        end
      end

      # The switch and the label column, the label first at label_position:
      # :start. As the tooltip's trigger the row takes its slot, its id and
      # its handlers, and hands its anchor to the switch, so the bubble sits
      # above it.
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
        parts = [ box(anchor:), (text_column unless labelled_by.present?) ]
        parts.reverse! if label_position == :start
        element_tag(:div, safe_join(parts.compact), **attrs)
      end

      # Poetry's switch and, while loading, the spinner and its announcement.
      def box(anchor:)
        parts = [ switch_control(anchor:), (spinner if loading), (announcement if loading) ]
        element_tag(:span, safe_join(parts.compact), **element_attributes(:box))
      end

      # Poetry's switch. A disabled one stays focusable: aria-disabled stops
      # Poetry's toggle, and it has no name, so it submits nothing.
      def switch_control(anchor:)
        own = {
          "aria-describedby" => described_by, "aria-invalid" => ("true" if error?),
          "aria-disabled" => ("true" if disabled), "aria-busy" => ("true" if loading)
        }.compact
        own["aria-labelledby"] = labelled_by if labelled_by.present?
        own["data-poetry--core--popper-target"] = "anchor" if anchor
        attrs = Poetry::Core::HTML::Attributes.merged(switch_attributes || {}, own).symbolize_keys.except(:id)
        render(Poetry::Ui::Switch::Component.new(id: control_id, checked: checked_state, name: (name unless disabled),
                                                 value:, unchecked_value:, size: poetry_size,
                                                 required: required && !optional, **attrs))
      end

      # Poetry's size axis calls the 40x24 track default.
      def poetry_size = size == :sm ? :sm : :default

      # The spinner, in the thumb's place: the stylesheet moves it with the
      # thumb.
      def spinner
        element_tag(:span, render(Community::AstryxComponentSpinner::Component.new(size: :sm)), **element_attributes(:spinner))
      end

      # The busy state, said once to assistive technology.
      def announcement
        element_tag(:span, say(:loading), **element_attributes(:status, { "role" => "status" }))
      end

      def text_column
        element_tag(:div, safe_join([ label_row, description_tag ].compact), **element_attributes(:text))
      end

      # The label, and the info tip beside it when label_tooltip: says more.
      # A button inside the label would also reach the switch, so the tip sits
      # next to it.
      def label_row
        return label_tag if label_tooltip.blank? || label_hidden

        tip = render(Community::AstryxComponentInfoTip::Component.new(label: say(:label_tooltip, label:), id: "#{control_id}-tip")) do
          label_tooltip
        end
        element_tag(:div, safe_join([ label_tag, tip ]), **element_attributes(:label_row))
      end

      def label_tag
        attrs = element_attributes(:label).symbolize_keys
        render(Poetry::Ui::Label::Component.new(for_id: control_id, **attrs).with_content(label_content))
      end

      # The icon, then the text and the mark in one run, so a long label wraps
      # with its mark after it.
      def label_content
        icon = render(Poetry::Ui::Icon::Component.new(name: label_icon)) if label_icon
        safe_join([ icon, content_tag(:span, safe_join([ label, mark ].compact)) ].compact)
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

      # The disabled message for assistive technology, which the switch's
      # aria-describedby names from the first render.
      def reason_tag
        return unless tooltip?

        element_tag(:span, disabled_message, **element_attributes(:reason, { "id" => reason_id, "hidden" => true }))
      end

      def described_by
        ids = [ (description_id if description.present?), (status_id if message?), (reason_id if tooltip?) ]
        ids.compact.join(" ").presence
      end

      def checked_state = ActiveModel::Type::Boolean.new.cast(checked) || false

      def tooltip? = disabled && disabled_message.present?
      def error? = status&.to_sym == :error
      def message? = status.present? && status_message.present?

      # The width's <style> block, scoped to the root. The value is a number
      # and a unit from a fixed list, so nothing a caller passes can close
      # the rule or the element.
      def width_style
        return unless width_value

        sheet = "[data-astryx-component-switch-width=\"#{width_scope}\"] { width: #{width_value}; }"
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
        message = "astryx_component_switch #{message}"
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

      def say(key, **values)
        t("community.astryx_component_switch.#{key}", default: ENGLISH.fetch(key), **values)
      end
    end
  end
end

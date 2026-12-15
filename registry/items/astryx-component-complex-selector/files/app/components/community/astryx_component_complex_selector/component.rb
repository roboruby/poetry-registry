# frozen_string_literal: true

module Community
  module AstryxComponentComplexSelector
    # A field whose control opens a panel of the host's own making: a grid,
    # a tree, a form with an Apply button. The trigger is drawn as a text
    # input is (the same 32px control, its edge, the chosen label or the
    # placeholder, a chevron that turns up while the panel is open) and the
    # panel is Poetry's popover under it, start-aligned, at least as wide
    # as the trigger.
    #
    # The block is the panel's content and is given the selector. A control
    # in it marked with selector.choice_attributes(value:, label:) chooses:
    # a click (or Enter) writes the hidden input (name:) and the trigger's
    # label, closes the panel and gives focus back to the trigger. A radio
    # marked that way is a draft instead: a control marked with
    # selector.apply_attributes chooses the checked one, and closing the
    # panel any other way puts the radios back on the chosen value. A
    # control marked with selector.close_attributes closes the panel. A
    # role="grid" in the panel takes the arrow keys across its cells, row
    # by row, with one tab stop.
    #
    # A choice may carry value_content: (choice_attributes(value:, label:,
    # value_content:)): the text the trigger shows in place of its label, such
    # as "Priority is Urgent". It follows each choice, an apply and a choose
    # event; the change event's label stays the choice's own.
    #
    # A host's own script in the panel chooses by dispatching a bubbling
    # community--astryx-component-complex-selector:choose event with
    # { value, label, value_content }: it commits and closes as a choice does. With
    # close: false as well it commits (the hidden field, the trigger's
    # label, the change event) and leaves the panel open.
    #
    # The label, description, marks, label tooltip and status are the
    # astryx-component-field item's. ArrowDown on the trigger opens the
    # panel as Enter and a click do; Escape and a press outside close it.
    #
    # Adapted from Astryx's ComplexSelector (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/ComplexSelector/ComplexSelector.tsx at v0.7.22, the
    # trigger's surface from Field/inputStyles.stylex.ts, the grid keys
    # from hooks/useGridFocus.ts and the placement from
    # Popover/usePopover.tsx.
    #
    # @example A choice the trigger words as a clause
    #   <%= astryx_component_complex_selector(id: "priority", name: "priority", label: "Priority", value: "urgent",
    #                                         trigger_label: "Priority is Urgent") do |selector| %>
    #     <%= tag.button("Urgent", type: "button", **selector.choice_attributes(value: "urgent", label: "Urgent", value_content: "Priority is Urgent")) %>
    #     <%= tag.button("Low", type: "button", **selector.choice_attributes(value: "low", label: "Low", value_content: "Priority is Low")) %>
    #   <% end %>
    #
    # @example A fruit picker whose panel is a list of choices
    #   <%= astryx_component_complex_selector(id: "fruit", name: "fruit", label: "Fruit", value: "apple", trigger_label: "Apple") do |selector| %>
    #     <%= tag.button("Apple", type: "button", **selector.choice_attributes(value: "apple", label: "Apple")) %>
    #     <%= tag.button("Pear", type: "button", **selector.choice_attributes(value: "pear", label: "Pear")) %>
    #   <% end %>
    #
    # @example A draft the person applies
    #   <%= astryx_component_complex_selector(id: "due", name: "due", label: "Deadline", value: "today", trigger_label: "Today") do |selector| %>
    #     <%= poetry_radio_group(name: "due_draft", value: "today", label: "When is it due?") do |group| %>
    #       <% group.with_item(value: "today", label: "Today", **selector.choice_attributes(value: "today", label: "Today")) %>
    #       <% group.with_item(value: "next-week", label: "Next week", **selector.choice_attributes(value: "next-week", label: "Next week")) %>
    #     <% end %>
    #     <%= poetry_button(**selector.apply_attributes) { "Apply" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_complex_selector

      SIZES = %i[sm md lg].freeze
      VARIANTS = %i[input secondary ghost].freeze
      STATUSES = %i[error warning success].freeze
      STATUS_VARIANTS = %i[attached detached tooltip].freeze
      PLACEMENTS = { below: :bottom, above: :top, start: :left, end: :right }.freeze
      ALIGNMENTS = %i[start center end].freeze
      GLYPHS = { error: :"circle-x", warning: :"triangle-alert", success: :"circle-check" }.freeze
      IDENTIFIER = "community--astryx-component-complex-selector"
      CHOICE = "data-astryx-component-complex-selector-value"
      CHOICE_LABEL = "data-astryx-component-complex-selector-label"
      CHOICE_TEXT = "data-astryx-component-complex-selector-value-content"
      APPLY = "data-astryx-component-complex-selector-apply"
      CLOSE = "data-astryx-component-complex-selector-close"
      # The tooltip's focus and blur actions, as they read on the box.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze
      private_constant :FOCUS_ACTIONS

      # The original's English, the default of each lookup.
      ENGLISH = {
        placeholder: "Select…", error: "Error details", warning: "Warning details", success: "Success details"
      }.freeze

      AGENT_RULES = [
        "The block is the panel: mark each control that chooses with **selector.choice_attributes(value:, label:); " \
        "never wire poetry--core--popover#close on a control inside it, the panel moves to the end of body.",
        "trigger_label: is what the closed trigger shows for value:; keep the two in step on the server, and give each " \
        "choice the same text as value_content: when it differs from its label.",
        "A radio marked with choice_attributes is a draft: pair it with a control carrying **selector.apply_attributes.",
        "A script in the panel chooses with a bubbling community--astryx-component-complex-selector:choose event, " \
        "detail { value, label }; add close: false to commit and keep the panel open.",
        "Listen for community--astryx-component-complex-selector:change (detail { value, label }) to act on a choice."
      ].freeze

      requires_content "the panel's content, marking its choices with selector.choice_attributes"

      use_stimulus do
        on :root do
          controller IDENTIFIER, unless: :disabled do
            register
            value :value, from: :value_string
            value :label, from: :label_string
            action :keydown, on: :keydown
            action :opened, on: "poetry:popover:open"
            action :closed, on: "poetry:popover:closed"
          end
        end
        on :box do
          controller(:popper) { target :anchor }
        end
        on :trigger do
          controller(IDENTIFIER, unless: :disabled) { target :trigger }
        end
        on :text do
          controller(IDENTIFIER, unless: :disabled) { target :text }
        end
        on :input do
          controller(IDENTIFIER, unless: :disabled) { target :input }
        end
      end

      option :id, :string, required: true,
                           doc: "The trigger's DOM id: the label's for, and the start of the field's other ids."
      option :label, :string, required: true, doc: "The field's label, which also names the panel."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :description, :string, doc: "Help text under the label, above the trigger."
      option :required, :boolean, default: false, doc: "Shows the Required mark and sets aria-required on the trigger."
      option :optional, :boolean, default: false, doc: "Shows the Optional mark; it wins over required:."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :name, :string, doc: "The form param the chosen value posts under, from a hidden field."
      option :value, :string, doc: "The chosen value: the hidden field's, and the one choices are marked against."
      option :trigger_label, :string, doc: "What the closed trigger shows for the chosen value."
      option :placeholder, :string, doc: "What the trigger shows while trigger_label: is blank (\"Select…\")."
      option :size, :symbol, default: :md, doc: "The trigger's height: sm 28px, md 32px, lg 36px."
      option :variant, :symbol, default: :input,
                                doc: "input draws a text input's edge; secondary the neutral fill of a secondary button; " \
                                     "ghost no fill until hovered."
      option :start_icon, :symbol, format: :"icon-name", doc: "An icon at the trigger's start, by its Lucide name."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the field; the trigger keeps its tab stop (aria-disabled) and opens nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the trigger and its description."
      option :loading, :boolean, default: false, doc: "Shows a spinner in the trigger and sets aria-busy."
      option :status, :symbol, doc: "error, warning or success: its glyph takes the chevron's place."
      option :status_message, :string, doc: "The status's message."
      option :status_variant, :symbol, default: :attached,
                                       doc: "attached tucks the message under the trigger (detached for secondary and " \
                                            "ghost); detached floats it below; tooltip shows only the glyph, a button " \
                                            "that shows the message."
      option :placement, :symbol, default: :below, doc: "Where the panel opens: below, above, start or end."
      option :alignment, :symbol, default: :start, doc: "The panel's alignment along that side: start, center or end."
      option :control_class, :string, doc: "Classes on the trigger's box, such as its width (w-70)."
      option :content_class, :string,
                             doc: "Classes on the panel: the popover restyle's padding steps and widths " \
                                  "(astryx-component-popover-padding-0, astryx-component-popover-width-80)."

      validates :size, inclusion: { in: SIZES }
      validates :variant, inclusion: { in: VARIANTS }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true
      validates :status_variant, inclusion: { in: STATUS_VARIANTS }
      validates :placement, inclusion: { in: PLACEMENTS.keys }
      validates :alignment, inclusion: { in: ALIGNMENTS }

      part "astryx-component-complex-selector", "The control: the trigger's box, its panel and the hidden value, " \
                                                "inside the field's column",
           states: {
             "data-size" => { condition: "always - the trigger's height", values: SIZES.map(&:to_s) },
             "data-variant" => { condition: "always - the trigger's look", values: VARIANTS.map(&:to_s) },
             "data-status" => { condition: "set when status: is", values: STATUSES.map(&:to_s) },
             "data-disabled" => "set when disabled: is",
             "data-placeholder" => "the trigger shows the placeholder (the controller flips it)"
           }
      part "astryx-component-complex-selector-box", "The bordered box round the trigger: the popover's anchor"
      part "astryx-component-complex-selector-start", "The start icon"
      part "popover-trigger", "The trigger, a button with role=combobox (aria-expanded while the panel is open) " \
                              "whose hit area covers the box; Poetry's popover finds it by this slot"
      part "astryx-component-complex-selector-text", "The chosen label or the placeholder, cut with an ellipsis"
      part "astryx-component-complex-selector-spinner", "With loading: the spinner"
      part "astryx-component-complex-selector-status", "The status glyph (a button with the tooltip variant)"
      part "astryx-component-complex-selector-chevron", "The chevron, turned up while the panel is open"
      part "astryx-component-complex-selector-input", "The hidden field posting the chosen value under name:"
      part "astryx-component-complex-selector-panel", "The panel: Poetry's popover content wearing the popover " \
                                                      "restyle, holding the block"

      # Raises without the panel's content.
      # @api private
      def before_render
        ensure_content!
      end

      # The field round the control.
      # @api private
      def call
        render(field) { control }
      end

      # The control's attributes: its size, look, status and states,
      # beside the host's.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-variant" => variant.to_s, "data-status" => status&.to_s }
        attrs["data-disabled"] = "" if disabled
        attrs["data-placeholder"] = "" if trigger_label.blank?
        super(attrs.compact)
      end

      # The attributes that make a control in the panel a choice: its
      # value and the label the trigger shows for it, and data-selected
      # while it is the chosen one.
      # value_content: is the text the trigger shows once it is chosen, in
      # place of the label (the original's renderValue, as text).
      def choice_attributes(value:, label: nil, value_content: nil)
        attrs = { CHOICE => value.to_s, CHOICE_LABEL => label&.to_s, CHOICE_TEXT => value_content&.to_s }
        attrs["data-selected"] = "" if chosen?(value)
        attrs.compact
      end

      # Whether +value+ is the chosen value.
      def chosen?(value) = self.value.present? && self.value.to_s == value.to_s

      # The attributes of a control that chooses the checked draft.
      def apply_attributes = { APPLY => "true" }

      # The attributes of a control that closes the panel.
      def close_attributes = { CLOSE => "true" }

      # The chosen value, for the controller.
      # @api private
      def value_string = value.to_s

      # The chosen label, for the controller.
      # @api private
      def label_string = trigger_label.to_s

      # Whether the disabled trigger explains itself in a tooltip.
      # @api private
      def disabled_message? = disabled && disabled_message.present?

      private

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id:, label:, label_hidden:, description:, required:, optional:, label_tooltip:, disabled:,
          status:, status_message:, status_variant: field_status_variant
        )
      end

      # A secondary or ghost trigger has no edge to tuck a message under.
      def field_status_variant
        variant != :input && status_variant.to_sym == :attached ? :detached : status_variant.to_sym
      end

      def control
        parts = [ opener, value_field, disabled_reason ]
        element_tag(:div, safe_join(parts.compact), **root_attributes)
      end

      # Enabled: Poetry's popover, the box its composed trigger. Disabled:
      # the box alone, inside Poetry's tooltip when it says why.
      def opener
        return box if disabled && !disabled_message?
        return disabled_tooltip if disabled

        options = { id: "#{id}-popover", label:, side: PLACEMENTS.fetch(placement.to_sym), align: alignment.to_sym,
                    side_offset: 4, content_class: panel_class }
        render(Poetry::Ui::Popover::Component.new(**options)) do |popover|
          popover.with_trigger(compose: true) { |wiring| box(flat(wiring)) }
          content
        end
      end

      def panel_class
        [ "astryx-component-popover astryx-component-button", css(:panel), content_class ].compact_blank.join(" ")
      end

      def disabled_tooltip
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, class: "contents",
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) { |wiring| box(tip: tip_wiring(wiring)) }
          disabled_message
        end
      end

      # The tooltip's wiring goes on the box, so the trigger keeps its own
      # aria-describedby (the tooltip writes its trigger's on open and
      # removes it on close). Hover anywhere on the box opens it, and so
      # does focus on the trigger inside: the focus and blur actions become
      # focusin and focusout. The box is already the tooltip's anchor.
      def tip_wiring(wiring)
        attrs = flat(wiring).merge("id" => wiring[:id] || wiring["id"]).except("data-poetry--core--popper-target")
        attrs["data-action"] = attrs["data-action"].to_s.gsub(Regexp.union(FOCUS_ACTIONS.keys), FOCUS_ACTIONS)
        attrs.compact_blank
      end

      # A composed trigger's wiring, flat: data-* and aria-* keys as
      # attribute names. The trigger keeps the id the label points at.
      def flat(wiring)
        data = wiring.fetch(:data, {}).to_h { |key, value| [ "data-#{key.to_s.dasherize}", value ] }
        wiring.except(:data, :id).transform_keys(&:to_s).merge(data)
      end

      # The box: the start icon, the trigger, the spinner, then the status
      # glyph or the chevron. The trigger's hit area covers the box, so a
      # press anywhere on it presses the trigger.
      def box(wiring = {}, tip: nil)
        parts = [ start_icon_tag, trigger(wiring), spinner, status_glyph || chevron ]
        attrs = element_attributes(:box, { "class" => [ css(:box), control_class ].compact_blank.join(" ") })
        attrs = attrs.merge(tip) if tip
        element_tag(:div, safe_join(parts.compact), **attrs)
      end

      def trigger(wiring)
        attrs = {
          "type" => "button", "role" => "combobox", "data-slot" => "popover-trigger",
          "aria-haspopup" => "dialog", "aria-expanded" => "false"
        }.merge(wiring).merge(field.control_attributes)
        attrs["aria-describedby"] = described_by
        attrs["aria-disabled"] = "true" if disabled
        attrs["aria-busy"] = "true" if loading
        attrs["aria-controls"] = nil if disabled
        text = element_tag(:span, trigger_label.presence || placeholder.presence || say(:placeholder),
                           **element_attributes(:text))
        element_tag(:button, text, **element_attributes(:trigger, attrs.compact))
      end

      def described_by
        [ field.control_attributes["aria-describedby"], ("#{id}-disabled-reason" if disabled_message?) ].compact.join(" ").presence
      end

      def start_icon_tag
        return unless start_icon

        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: start_icon)),
                    **element_attributes(:start, { "aria-hidden" => "true" }))
      end

      def spinner
        return unless loading

        render(Poetry::Ui::Spinner::Component.new(**element_attributes(:spinner).symbolize_keys))
      end

      def chevron
        element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :"chevron-down")),
                    **element_attributes(:chevron, { "aria-hidden" => "true" }))
      end

      # The status glyph takes the chevron's place: plain beside an
      # attached message, a button that shows the message for the tooltip
      # variant, none for a detached one.
      def status_glyph
        return unless status && field_status_variant != :detached

        glyph = render(Poetry::Ui::Icon::Component.new(name: GLYPHS.fetch(status.to_sym)))
        if field_status_variant == :tooltip && status_message.present?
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

      def value_field
        return if name.blank?

        attrs = { "type" => "hidden", "name" => name, "value" => value.to_s, "disabled" => (true if disabled) }
        element_tag(:input, **element_attributes(:input, attrs.compact))
      end

      def disabled_reason
        return unless disabled_message?

        content_tag(:span, disabled_message, id: "#{id}-disabled-reason", hidden: true)
      end

      def say(key)
        t("community.astryx_component_complex_selector.#{key}", default: ENGLISH.fetch(key))
      end
    end
  end
end

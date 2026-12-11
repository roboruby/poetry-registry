# frozen_string_literal: true

module Community
  module AstryxComponentCheckboxList
    # A group of checkboxes for choosing several values: the field item's
    # label, description, marks and status round a role="group" that holds
    # the list item's rows, one checkbox each.
    #
    # The block takes the list: list.item(label:, value:, ...) renders one
    # row, an <li> that is the item port with the checkbox in its start
    # content, the label and description in its text and the host's end
    # content after them. The row's label is a <label> for the checkbox
    # whose hit area covers the whole row, so a press anywhere on the row
    # toggles its checkbox, and the checkbox stays the row's one tab stop.
    # A checked row is tinted with the primary at 20%, read from the
    # checkbox's live state, so the tint follows every toggle.
    #
    # value: is the array of checked values; without it each row takes
    # checked: (true, false or :indeterminate). With name: every checked
    # row posts its value as name[], after Rails' blank name[] so an empty
    # choice posts too. required: makes the browser block a submit while no
    # box is checked; disabled: and read_only: hold every row, and
    # disabled_message: says why in a tooltip on hover and focus.
    #
    # Adapted from Astryx's CheckboxList and CheckboxListItem (MIT,
    # Copyright (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/CheckboxList/CheckboxList.tsx, CheckboxListItem.tsx,
    # CheckboxListContext.tsx and requiredGroup.ts at v0.7.22. Its
    # changeAction (an optimistic toggle with a spinner while a promise
    # runs) and its width are not ported.
    #
    # @example Notification preferences that post the checked channels
    #   <%= astryx_component_checkbox_list(label: "Notification preferences", description: "Choose how you would like to be notified",
    #                                      name: "channels", value: %w[email], dividers: true) do |list| %>
    #     <%= list.item(label: "Email", value: "email", description: "Weekly digest every Monday") %>
    #     <%= list.item(label: "SMS", value: "sms", description: "Standard messaging rates apply") %>
    #   <% end %>
    # @example A row with a badge at its end
    #   <%= astryx_component_checkbox_list(label: "Add-on packages", name: "packages", value: %w[free]) do |list| %>
    #     <%= list.item(label: "Pro tier", value: "pro", description: "Advanced analytics and integrations") do |row| %>
    #       <% row.with_end_content { poetry_badge(variant: :info) { "$9/mo" } } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_checkbox_list

      DENSITIES = Community::AstryxComponentItem::Component::DENSITIES
      ALIGNS = Community::AstryxComponentItem::Component::ALIGNS
      STATUSES = %i[error warning success].freeze
      # The original's check, a 10-unit path at a 1.5 stroke, as the
      # checkbox input item draws it in its marks.
      CHECK = "M8.5 2.5L4 7.5L1.5 5"
      # The tooltip's own focus and blur actions move to focusin and
      # focusout, so focus on a checkbox inside the group opens it.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze

      AGENT_RULES = [
        "Render the rows in the block with list.item(label:, value:, ...); never put another element straight inside the list.",
        "value: is the array of checked values and every row then needs value:; without value: each row takes checked:.",
        "Give it name: to post the checked values as name[]; required: blocks a submit only with name:.",
        "Explain a disabled group with disabled_message:, never by wrapping it in a tooltip.",
        "A row's whole surface toggles its checkbox; put a link or a button in with_end_content, never in the label."
      ].freeze

      requires_content "the rows: list.item(label: ..., value: ...) for each"

      use_stimulus do
        on :root do
          controller :"community--astryx-component-checkbox-list", if: :required_group? do
            register
          end
        end
        on :box do
          controller :"community--astryx-component-checkbox-input" do
            register
          end
        end
      end

      option :label, :string, required: true, doc: "The group's label, which names it; always rendered for assistive technology."
      option :id, :string, doc: "The group's DOM id; the label's, description's, status's and rows' ids start with it."
      option :name, :string, doc: "The form name: each checked row posts its value as name[], after a blank name[]."
      option :value, ActiveModel::Type::Value.new,
             doc: "The checked values (an array); every row then needs value:. Without it each row takes checked:."
      option :description, :string, doc: "Help text under the label, which also describes the group."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :required, :boolean, default: false,
                                  doc: "At least one box must be checked: the \"∙ Required\" mark, and the browser blocks a submit " \
                                       "while none is (with name:)."
      option :optional, :boolean, default: false, doc: "The \"∙ Optional\" mark; it wins over required:."
      option :status, :symbol, doc: "error, warning or success; error sets aria-invalid on every checkbox."
      option :status_message, :string, doc: "The status's message, under the group with its glyph."
      option :density, :symbol, default: :balanced,
                                doc: "The rows' block padding: compact 4px (with 20px boxes), balanced 8px, spacious 12px."
      option :dividers, :boolean, default: false, doc: "Rules a line between the rows, which are then square."
      option :disabled, :boolean, default: false,
                                  doc: "Holds and dims every row; the checkboxes stay focusable and post nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the group on hover and on keyboard focus."
      option :read_only, :boolean, default: false, doc: "Shows every row at full strength and refuses every toggle."

      validates :density, inclusion: { in: DENSITIES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true

      part "astryx-component-checkbox-list", "The role=group holding the rows, named by the label and described by the description",
           states: {
             "data-density" => { condition: "always", values: DENSITIES.map(&:to_s) },
             "data-disabled" => { condition: "set when disabled: is", values: %w[true] },
             "data-read-only" => { condition: "set when read_only: is", values: %w[true] }
           }
      part "astryx-component-checkbox-list-trigger", "With a disabled message, the tooltip's trigger round the group " \
                                                     "(it takes the tooltip's slot, tooltip-trigger)"
      part "astryx-component-checkbox-list-label", "A row's label: a <label> for its checkbox whose hit area covers the row"
      part "astryx-component-checkbox-list-box", "A row's box: the checkbox input item's root round Poetry's checkbox, " \
                                                 "its marks and, while loading, the spinner (it takes that item's slot, " \
                                                 "astryx-component-checkbox-input)"
      part "astryx-component-checkbox-list-description", "A row description's hidden copy, which describes its checkbox"
      part "astryx-component-checkbox-list-reason", "The disabled message's hidden copy, which describes the group and each checkbox"
      part "astryx-component-checkbox-list-blank", "With name:, the blank name[] posted before the checked values"

      # The field round the group, inside the tooltip when a disabled group
      # says why.
      # @api private
      def call
        render(field) { tooltip? ? tooltip : group }
      end

      # One row: astryx_component_list's item, an <li> at the list's
      # density, with the checkbox before the label and the host's end
      # content after it (row.with_end_content in the block).
      # @param label [String] the row's text, which names its checkbox
      # @param value [String, nil] the value it posts and the key value: checks it by
      # @param description [String, nil] text under the label, which describes the checkbox
      # @param align [Symbol] center, start or first_line: where the box and the end content sit
      # @param disabled [Boolean] holds and dims this row
      # @param loading [Boolean] a spinner over the box; the row refuses every toggle
      # @param checked [Boolean, Symbol, nil] true, false or :indeterminate, without the list's value:
      # @param attributes [Hash] HTML attributes for the row
      # @return [ActiveSupport::SafeBuffer] the row
      def item(label:, value: nil, description: nil, align: :center, disabled: false, loading: false, checked: nil, **attributes, &block)
        raise ArgumentError, "astryx_component_checkbox_list item: call it on the list the block yields" unless @list

        row_value = value&.to_s.presence
        raise ArgumentError, "astryx_component_checkbox_list item #{label.inspect} needs value: when the list has value:" if collection? && !row_value

        @rows = (@rows || 0) + 1
        row = Row.new(id: "#{control_id}-option-#{@rows}", value: row_value, description:, disabled: disabled || self.disabled,
                      loading:, state: row_state(row_value, checked))
        mode = if row.disabled then "disabled"
        elsif read_only then "read-only"
        else "interactive"
        end
        data = (attributes.delete(:data) || {}).merge(astryx_component_checkbox_list_row: mode)
        aria = (attributes.delete(:aria) || {}).merge(busy: ("true" if loading)).compact
        own = label_tag(label, row)
        start = box(row)
        @list.item(label:, description:, align:, disabled: row.disabled, label_lines: 1, data:, aria:, **attributes) do |item|
          item.with_start_content_content(start)
          block&.call(item)
          own
        end
      end

      # The group's attributes: its role, its name and description, and its
      # states as data.
      def root_attributes
        attrs = { "id" => control_id, "role" => "group", "aria-labelledby" => field.label_id,
                  "aria-describedby" => described_by, "aria-disabled" => ("true" if disabled),
                  "data-density" => density.to_s, "data-disabled" => ("true" if disabled),
                  "data-read-only" => ("true" if read_only) }
        super(attrs.compact)
      end

      # The group's id, which every other id starts with.
      def control_id = @control_id ||= id.presence || poetry_instance_id("astryx-component-checkbox-list")

      # The disabled message's id.
      def reason_id = "#{control_id}-reason"

      private

      # One row's state, worked out once.
      Row = Struct.new(:id, :value, :description, :disabled, :loading, :state, keyword_init: true) do
        def label_id = "#{id}-label"
        def description_id = "#{id}-description"
      end

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: control_id, label:, label_hidden:, description:, required:, optional:, disabled:,
          status:, status_message:, status_variant: :detached, group: true
        )
      end

      # The group: Rails' blank name[], the rows in the list item's list and
      # the disabled message's copy.
      def group
        element_tag(:div, safe_join([ blank_tag, rows, reason_tag ].compact), **root_attributes.symbolize_keys)
      end

      # The list item's list, whose block reads this one's: the rows the
      # host's list.item calls render.
      def rows
        render(Community::AstryxComponentList::Component.new(density:, dividers:)) do |list|
          @list = list
          ensure_content!
          content
        end
      end

      # A disabled group with a reason: Poetry's tooltip above the group,
      # opened by hover anywhere on it and by focus on any checkbox inside.
      def tooltip
        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200,
                                                  content_class: css(:bubble))) do |tip|
          tip.with_trigger(compose: true) { |wiring| trigger(wiring) }
          disabled_message
        end
      end

      # The trigger round the group: the tooltip's slot, id and handlers,
      # its focus and blur moved to focusin and focusout.
      def trigger(wiring)
        wiring = wiring.deep_dup
        data = wiring[:data]
        data[:action] = data[:action].to_s.gsub(Regexp.union(FOCUS_ACTIONS.keys), FOCUS_ACTIONS) if data
        attrs = Poetry::Core::HTML::Attributes.merged(element_attributes(:trigger).except("data-slot"), wiring)
        element_tag(:div, group, **attrs.symbolize_keys)
      end

      # The row's label: the item's label text, a <label> for the checkbox
      # whose hit area the stylesheet stretches over the row.
      def label_tag(text, row)
        element_tag(:label, text, **element_attributes(:label, { "for" => row.id, "id" => row.label_id }))
      end

      # The checkbox input item's root, row and box round Poetry's checkbox,
      # so the box wears that item's look and its controller holds the
      # clicks of a read-only or loading row. The checkbox is named by the
      # row's label and described by the description's copy.
      def box(row)
        attrs = {
          "data-slot" => "astryx-component-checkbox-input", "data-size" => (density == :compact ? "sm" : "md"),
          "data-label-hidden" => "true", "data-disabled" => ("true" if row.disabled),
          "data-read-only" => ("true" if read_only), "data-loading" => ("true" if row.loading)
        }.compact
        parts = [ checkbox(row), marks, (spinner if row.loading) ]
        inner = element_tag(:span, safe_join(parts.compact), "data-slot": "astryx-component-checkbox-input-box")
        line = element_tag(:div, inner, class: "astryx-component-checkbox-input-row", "data-slot": "astryx-component-checkbox-input-row")
        element_tag(:div, safe_join([ line, description_copy(row) ].compact), **element_attributes(:box, attrs))
      end

      # Poetry's checkbox. With name: and the row's value it posts name[];
      # a disabled row stays focusable through aria-disabled and posts
      # nothing.
      def checkbox(row)
        described = [ (row.description_id if row.description.present?), (reason_id if tooltip?) ].compact.join(" ").presence
        own = {
          "aria-labelledby": row.label_id, "aria-describedby": described, "aria-invalid": ("true" if error?),
          "aria-disabled": ("true" if row.disabled), "aria-readonly": ("true" if read_only),
          "aria-busy": ("true" if row.loading)
        }.compact
        posted = name.present? && row.value && !row.disabled ? "#{name}[]" : nil
        render(Poetry::Ui::Checkbox::Component.new(id: row.id, checked: row.state, name: posted, value: row.value.to_s,
                                                   unchecked_value: nil, **own))
      end

      # The original's check and its bar, shown by the checkbox input
      # item's stylesheet from the checkbox's live state.
      def marks
        check = content_tag(:svg, tag.path(d: CHECK, stroke: "currentColor", "stroke-width": "1.5", fill: "none",
                                           "stroke-linecap": "round", "stroke-linejoin": "round"),
                            viewBox: "0 0 10 10", focusable: "false")
        element_tag(:span, safe_join([ check, tag.span ]), "data-slot": "astryx-component-checkbox-input-marks", "aria-hidden": "true")
      end

      def spinner
        element_tag(:span, render(Community::AstryxComponentSpinner::Component.new(size: :sm, shade: :inherit)),
                    "data-slot": "astryx-component-checkbox-input-spinner")
      end

      # The description's copy that describes the checkbox: hidden, so a
      # screen reader's reading cursor meets it once, in the row.
      def description_copy(row)
        return if row.description.blank?

        element_tag(:span, row.description, **element_attributes(:description, { "id" => row.description_id, "hidden" => true }))
      end

      def blank_tag
        return if name.blank? || disabled

        element_tag(:input, **element_attributes(:blank, { "type" => "hidden", "name" => "#{name}[]", "value" => "",
                                                                "autocomplete" => "off" }))
      end

      def reason_tag
        return unless tooltip?

        element_tag(:span, disabled_message, **element_attributes(:reason, { "id" => reason_id, "hidden" => true }))
      end

      def described_by
        [ field.control_attributes["aria-describedby"], (reason_id if tooltip?) ].compact.join(" ").presence
      end

      # true, false or :indeterminate: from value: in a list that has it,
      # from checked: otherwise.
      def row_state(row_value, checked)
        return Array(value).map(&:to_s).include?(row_value) if collection?
        return :indeterminate if checked.to_s == "indeterminate"

        ActiveModel::Type::Boolean.new.cast(checked) || false
      end

      def collection? = !value.nil?
      def tooltip? = disabled && disabled_message.present?
      def error? = status&.to_sym == :error

      # A group whose browser check runs: required, not optional, and
      # neither disabled nor read-only, as the original's.
      def required_group? = required && !optional && !disabled && !read_only
    end
  end
end

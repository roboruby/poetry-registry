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
    # label_lines: and description_lines: (1 to 10) clamp every row's label
    # and description with an ellipsis; list.item takes its own to override
    # them for one row.
    #
    # live_status: true is the field's status seam: the field renders its
    # message box for each status in a <template>, and a host's script sets
    # or clears the status by writing the field's status and message
    # values; the group's aria-describedby and every box's aria-invalid
    # follow.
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
          controller :"community--astryx-component-checkbox-list", if: :controlled? do
            register
            value :required, from: :required_group?
            value :live, from: :live_status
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
      option :label_lines, :integer, doc: "Every row's label is clamped to 1 to 10 lines with an ellipsis (one line by default); a row's own label_lines: wins."
      option :description_lines, :integer, doc: "Every row's description is clamped to 1 to 10 lines with an ellipsis (one line by default); a row's own description_lines: wins."
      option :dividers, :boolean, default: false, doc: "Rules a line between the rows, which are then square."
      option :disabled, :boolean, default: false,
                                  doc: "Holds and dims every row; the checkboxes stay focusable and post nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the group on hover and on keyboard focus."
      option :read_only, :boolean, default: false, doc: "Shows every row at full strength and refuses every toggle."
      option :live_status, :boolean, default: false,
                           doc: "The status can change in the browser: a host's script writes the field's status and " \
                                "message values (astryx-component-field's live_status:)."

      validates :density, inclusion: { in: DENSITIES }
      validates :label_lines, :description_lines, inclusion: { in: 1..Community::AstryxComponentItem::Component::MAX_LINES }, allow_nil: true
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
      # @param label_lines [Integer, nil] clamps this row's label to 1 to 10 lines; the list's label_lines: otherwise
      # @param description_lines [Integer, nil] clamps this row's description to 1 to 10 lines; the list's description_lines: otherwise
      # @param attributes [Hash] HTML attributes for the row
      # @return [ActiveSupport::SafeBuffer] the row
      def item(label:, value: nil, description: nil, align: :center, disabled: false, loading: false, checked: nil, label_lines: nil, description_lines: nil, **attributes, &block)
        raise ArgumentError, "astryx_component_checkbox_list item: call it on the list the block yields" unless @list

        row_value = value&.to_s.presence
        raise ArgumentError, "astryx_component_checkbox_list item #{label.inspect} needs value: when the list has value:" if collection? && !row_value

        @rows = (@rows || 0) + 1
        row = Row.new(id: "#{control_id}-option-#{@rows}", label:, value: row_value, description:, disabled: disabled || self.disabled,
                      loading:, state: row_state(row_value, checked))
        mode = if row.disabled then "disabled"
        elsif read_only then "read-only"
        else "interactive"
        end
        data = (attributes.delete(:data) || {}).merge(astryx_component_checkbox_list_row: mode)
        aria = (attributes.delete(:aria) || {}).merge(busy: ("true" if loading)).compact
        own = label_tag(label, row)
        start = box(row)
        @list.item(label:, description:, align:, disabled: row.disabled, data:, aria:,
                   label_lines: label_lines || self.label_lines || 1, description_lines: description_lines || self.description_lines,
                   **attributes) do |item|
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
      Row = Struct.new(:id, :label, :value, :description, :disabled, :loading, :state, keyword_init: true) do
        def label_id = "#{id}-label"
        def description_id = "#{id}-description"
      end

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: control_id, label:, label_hidden:, description:, required:, optional:, disabled:,
          status:, status_message:, status_variant: :detached, group: true, live_status:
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

      # The checkbox input item, as its box alone (labelled_by: the row's
      # label), so the box wears that item's look and its controller holds
      # the clicks of a read-only or loading row. With name: and the row's
      # value it posts name[], with no unchecked value; a disabled row stays
      # focusable through aria-disabled and posts nothing. The checkbox is
      # named by the row's label and described by the description's copy.
      def box(row)
        described = [ (row.description_id if row.description.present?), (reason_id if tooltip?) ].compact.join(" ").presence
        own = { "aria-describedby": described, "aria-invalid": ("true" if error?) }.compact
        posted = name.present? && row.value ? "#{name}[]" : nil
        input = render(Community::AstryxComponentCheckboxInput::Component.new(
                         id: row.id, label: row.label, labelled_by: row.label_id, checked: row.state, name: posted, value: row.value.to_s,
                         unchecked_value: nil, size: (density == :compact ? :sm : :md), disabled: row.disabled,
                         read_only:, loading: row.loading, checkbox_attributes: own
                       ))
        safe_join([ input, description_copy(row) ].compact)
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

      # Whether the controller is on: for the browser's required check, or
      # to keep the group's and the boxes' marks in step with a live status.
      def controlled? = required_group? || live_status
    end
  end
end

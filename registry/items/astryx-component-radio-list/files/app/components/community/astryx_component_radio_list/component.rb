# frozen_string_literal: true

module Community
  module AstryxComponentRadioList
    # A group of radio buttons for choosing one value: the field item's
    # label, description, marks and status round a role="radiogroup" that
    # holds one row per option.
    #
    # The block takes the list: list.item(label:, value:, ...) renders one
    # row, the item port with a native radio laid over the radio indicator
    # in its start content, the label and description beside it and the
    # host's end content after them. The radio is transparent and the size
    # of the circle, so the browser's own arrows, single Tab stop and form
    # post are the list's. The row's label is a <label> for the radio whose
    # hit area covers the whole row, so a press anywhere on the row chooses
    # it. A press on a row tints its circle on hover; keyboard focus rings
    # the circle.
    #
    # value: is the checked row's value (every row then needs value:); with
    # no value nothing is checked and nothing posts. required: puts native
    # required on every radio, disabled: holds every row (the radios stay
    # focusable through aria-disabled and post nothing) and disabled_message:
    # says why in a tooltip on hover and focus. Choosing a row dispatches
    # community--astryx-component-radio-list:change with { value }.
    #
    # live_status: true is the field's status seam: the field renders its
    # message box for each status in a <template>, and a host's script sets
    # or clears the status by writing the field's status and message
    # values; the group's aria-invalid and aria-describedby, and the
    # required radios' aria-invalid, follow.
    #
    # Adapted from Astryx's RadioList and RadioListItem (MIT, Copyright (c)
    # 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/RadioList/RadioList.tsx, RadioListItem.tsx,
    # RadioListReasonContext.ts and utils/radioGroupTabStop.ts at v0.7.22.
    # Its width option and its touch press release are not ported.
    #
    # @example Notification preference that posts the chosen channel
    #   <%= astryx_component_radio_list(label: "Notification preference", description: "Choose how you would like to be notified",
    #                                   name: "channel", value: "email") do |list| %>
    #     <%= list.item(label: "Email", value: "email", description: "Receive notifications via email") %>
    #     <%= list.item(label: "SMS", value: "sms", description: "Standard messaging rates apply") %>
    #   <% end %>
    # @example A horizontal list with end content
    #   <%= astryx_component_radio_list(label: "Plan", orientation: :horizontal, name: "plan") do |list| %>
    #     <%= list.item(label: "Pro", value: "pro") do |row| %>
    #       <% row.with_end_content { poetry_badge(variant: :info) { "$9/mo" } } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_radio_list

      ORIENTATIONS = %i[vertical horizontal].freeze
      SIZES = %i[sm md].freeze
      ALIGNS = Community::AstryxComponentItem::Component::ALIGNS
      FIELD = Community::AstryxComponentField::Component::CONTROLLER
      STATUSES = %i[error warning success].freeze
      # The tooltip's own focus and blur actions move to focusin and
      # focusout, so focus on a radio inside the group opens it.
      FOCUS_ACTIONS = { "focus->" => "focusin->", "blur->" => "focusout->" }.freeze

      AGENT_RULES = [
        "Render the rows in the block with list.item(label:, value:, ...); every row needs value:.",
        "value: is the one checked value; leave it out for nothing checked. Give the list name: to post it.",
        "Explain a disabled list with disabled_message:, never by wrapping it in a tooltip.",
        "A row's whole surface chooses its radio; put a link or a button in with_end_content, never in the label.",
        "Listen for community--astryx-component-radio-list:change (detail: { value }) to follow the choice."
      ].freeze

      requires_content "the rows: list.item(label: ..., value: ...) for each"

      use_stimulus do
        on :root do
          controller :"community--astryx-component-radio-list" do
            register
          end
          controller(FIELD) { target :control, if: :live_status }
        end
        on(:input) { controller(FIELD) { target :invalid, if: :live_required? } }
      end

      option :label, :string, required: true, doc: "The group's label, which names it; always rendered for assistive technology."
      option :id, :string, doc: "The group's DOM id; the label's, description's, status's and rows' ids start with it."
      option :name, :string, doc: "The form name the radios share; the checked row posts its value under it."
      option :value, :string, doc: "The checked row's value; none leaves every radio unchecked."
      option :description, :string, doc: "Help text under the label, which also describes the group."
      option :label_hidden, :boolean, default: false, doc: "Keeps the label and the description for assistive technology only."
      option :label_tooltip, :string, doc: "Help shown by an info tip after the label."
      option :orientation, :symbol, default: :vertical, doc: "vertical is a column 8px apart; horizontal a row 20px apart that wraps."
      option :size, :symbol, default: :md, doc: "The circle: md 24px, sm 20px."
      option :required, :boolean, default: false,
                                  doc: "The \"∙ Required\" mark and native required on every radio, so the browser blocks a submit with none chosen."
      option :optional, :boolean, default: false, doc: "The \"∙ Optional\" mark; it wins over required:."
      option :status, :symbol, doc: "error, warning or success; error sets aria-invalid on the group and on required radios."
      option :status_message, :string, doc: "The status's message, under the group with its glyph."
      option :disabled, :boolean, default: false,
                                  doc: "Holds and dims every row; the radios stay focusable and post nothing."
      option :disabled_message, :string, doc: "With disabled:, why: a tooltip above the group on hover and on keyboard focus."
      option :live_status, :boolean, default: false,
                                     doc: "The status can change in the browser: a host's script writes the field's status and " \
                                          "message values (astryx-component-field's live_status:)."

      validates :orientation, inclusion: { in: ORIENTATIONS }
      validates :size, inclusion: { in: SIZES }
      validates :status, inclusion: { in: STATUSES }, allow_nil: true

      part "astryx-component-radio-list", "The role=radiogroup holding the rows, named by the label and described by the description",
           states: {
             "data-orientation" => { condition: "always", values: ORIENTATIONS.map(&:to_s) },
             "data-size" => { condition: "always", values: SIZES.map(&:to_s) },
             "data-disabled" => { condition: "set when disabled: is", values: %w[true] }
           }
      part "astryx-component-radio-list-trigger", "With a disabled message, the tooltip's trigger round the group " \
                                                  "(it takes the tooltip's slot, tooltip-trigger)"
      part "astryx-component-radio-list-label", "A row's label: a <label> for its radio whose hit area covers the row"
      part "astryx-component-radio-list-description", "A row description's hidden copy, which describes its radio"
      part "astryx-component-radio-list-reason", "The disabled message's hidden copy, which describes the group and each radio"
      part "astryx-component-radio-list-control", "The circle's box, holding the indicator and the transparent radio over it"
      part "astryx-component-radio-list-input", "The native radio, the row's one focusable control"

      # What a row's block reads: the item's end content, and a start content
      # that follows the circle.
      # @api private
      class RowSlots
        def initialize(item)
          @item = item
        end

        # The host's own start content, after the circle.
        # @return [ActiveSupport::SafeBuffer, nil]
        attr_reader :start

        def with_start_content(*, **, &block)
          @start = block.call.to_s
        end

        def method_missing(name, ...) = @item.public_send(name, ...)
        def respond_to_missing?(name, include_private = false) = @item.respond_to?(name, include_private) || super
      end

      # The field round the group, inside the tooltip when a disabled list
      # says why.
      # @api private
      def call
        render(field) { tooltip? ? tooltip : group }
      end

      # One row: astryx_component_item with the radio in its start content,
      # the label a <label> for it and the host's end content after them
      # (row.with_end_content in the block).
      # @param label [String] the row's text, which names its radio
      # @param value [String] the value it posts and the key value: checks it by
      # @param description [String, nil] text under the label, which describes the radio
      # @param align [Symbol] center, start or first_line: where the circle and the end content sit
      # @param disabled [Boolean] holds and dims this row; its radio is natively disabled
      # @param aria_label [String, nil] names the radio in place of the label
      # @param attributes [Hash] HTML attributes for the row
      # @return [ActiveSupport::SafeBuffer] the row
      def item(label:, value:, description: nil, align: :center, disabled: false, aria_label: nil, **attributes, &block)
        raise ArgumentError, "astryx_component_radio_list item: call it on the list the block yields" unless @rendering

        row_value = value.to_s
        raise ArgumentError, "astryx_component_radio_list item #{label.inspect} needs value:" if row_value.blank?

        @rows = (@rows || 0) + 1
        row = Row.new(id: "#{control_id}-option-#{@rows}", label:, value: row_value, description:, aria_label:,
                      own_disabled: disabled, disabled: disabled || self.disabled)
        data = (attributes.delete(:data) || {}).merge(astryx_component_radio_list_row: row.disabled ? "disabled" : "interactive",
                                                      astryx_indicator_scope: (true unless row.disabled))
        own = label_tag(label, row)
        render(Community::AstryxComponentItem::Component.new(as: :div, label:, description:, align:, disabled: row.disabled,
                                                             label_lines: 1, data:, **attributes)) do |item|
          slots = RowSlots.new(item)
          block&.call(slots)
          item.with_start_content_content(safe_join([ circle(row), slots.start ].compact))
          own
        end
      end

      # The group's attributes: its role, its name and description, and its
      # states as data.
      def root_attributes
        attrs = { "id" => control_id, "role" => "radiogroup", "aria-labelledby" => field.label_id,
                  "aria-describedby" => described_by, "aria-disabled" => ("true" if disabled),
                  "aria-invalid" => ("true" if error?), "aria-required" => ("true" if required && !optional),
                  "data-orientation" => orientation.to_s, "data-size" => size.to_s, "data-disabled" => ("true" if disabled) }
        super(attrs.compact)
      end

      # The group's id, which every other id starts with.
      def control_id = @control_id ||= id.presence || poetry_instance_id("astryx-component-radio-list")

      # The disabled message's id.
      def reason_id = "#{control_id}-reason"

      # Whether the required radios keep their aria-invalid in step with a
      # status set in the browser.
      # @api private
      def live_required? = live_status && required

      private

      # One row's state, worked out once.
      Row = Struct.new(:id, :label, :value, :description, :aria_label, :own_disabled, :disabled, keyword_init: true) do
        def label_id = "#{id}-label"
        def description_id = "#{id}-description"
      end

      def field
        @field ||= Community::AstryxComponentField::Component.new(
          id: control_id, label:, label_hidden:, label_tooltip:, description:, required:, optional:, disabled:,
          status:, status_message:, status_variant: :detached, group: true, live_status:
        )
      end

      # The group: the host's rows and the disabled message's copy.
      def group
        @rendering = true
        ensure_content!
        element_tag(:div, safe_join([ content, reason_tag ].compact), **root_attributes.symbolize_keys)
      end

      # A disabled list with a reason: Poetry's tooltip above the group,
      # opened by hover anywhere on it and by focus on any radio inside.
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

      # The row's label: the item's label text, a <label> for the radio
      # whose hit area the stylesheet stretches over the row.
      def label_tag(text, row)
        element_tag(:label, text, **element_attributes(:label, { "for" => row.id, "id" => row.label_id }))
      end

      # The circle's box: the radio indicator and, laid over it, the native
      # radio. The radio is named by the row's label and described by the
      # description's copy and the disabled reason.
      def circle(row)
        checked = value.present? && value == row.value
        indicator = render(Community::AstryxComponentRadioIndicator::Component.new(
                             state: checked ? :checked : :unchecked, size:, disabled: row.disabled
                           ))
        element_tag(:div, safe_join([ input_tag(row, checked), indicator, description_copy(row) ].compact),
                    **element_attributes(:control, { "data-size" => size.to_s }))
      end

      # A radio of a disabled list stays focusable through aria-disabled and
      # is detached from the form (form="") so it posts nothing; a disabled
      # row's radio is natively disabled.
      def input_tag(row, checked)
        kept = disabled && !row.own_disabled
        described = [ (row.description_id if row.description.present?), (reason_id if tooltip?) ].compact.join(" ").presence
        attrs = { "type" => "radio", "id" => row.id, "name" => group_name, "value" => row.value, "checked" => (true if checked),
                  "disabled" => (true if row.disabled && !kept), "aria-disabled" => ("true" if kept), "form" => ("" if kept),
                  "required" => (true if required),
                  "aria-invalid" => (error? ? "true" : "false" if required),
                  "aria-label" => row.aria_label, "aria-labelledby" => (row.label_id unless row.aria_label),
                  "aria-describedby" => described }.compact
        attrs["form"] = "" if kept
        element_tag(:input, **element_attributes(:input, attrs))
      end

      # The description's copy that describes the radio: hidden, so a screen
      # reader's reading cursor meets it once, in the row.
      def description_copy(row)
        return if row.description.blank?

        element_tag(:span, row.description, **element_attributes(:description, { "id" => row.description_id, "hidden" => true }))
      end

      def reason_tag
        return unless tooltip?

        element_tag(:span, disabled_message, **element_attributes(:reason, { "id" => reason_id, "hidden" => true }))
      end

      def described_by
        [ field.control_attributes["aria-describedby"], (reason_id if tooltip?) ].compact.join(" ").presence
      end

      # The radios' shared name: the host's, or one of the group's own so the
      # browser still groups them.
      def group_name = name.presence || "#{control_id}-choice"

      def tooltip? = disabled && disabled_message.present?
      def error? = status&.to_sym == :error
    end
  end
end

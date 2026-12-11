# frozen_string_literal: true

module Community
  module AstryxComponentSegmentedControl
    # A segmented control: one choice from a small set of segments on a
    # tinted track, the chosen one raised on a surface-coloured pill that
    # slides to the next choice. It is Poetry's single toggle group
    # (role="radiogroup", each segment a role="radio" button carrying
    # aria-checked), named by label:, with two behaviours the original has
    # and the group lacks: the arrow keys, Home and End select the segment
    # they move to, and pressing the selected segment keeps it selected, so
    # the control always holds one value. A segment disabled on its own is
    # skipped by the arrows and cannot be chosen. disabled: true dims the
    # whole control and blocks every choice while the selected segment keeps
    # the Tab stop; disabled_message: says why in a tooltip above it, on
    # hover and on keyboard focus.
    #
    # Segments are declared in the block with control.item(value:, label:,
    # icon:, label_hidden:, disabled:). The choice is UI state: the group
    # dispatches poetry:toggle-group:change with the new value.
    #
    # Adapted from Astryx's SegmentedControl (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/SegmentedControl/SegmentedControl.tsx and
    # SegmentedControlItem.tsx at v0.7.22, the selection's slide from
    # useSegmentedSelectionMotion.ts, the hover and press tints from
    # utils/interactionOverlay.stylex.ts and the focus ring from
    # utils/focusOutline.stylex.ts.
    #
    # @example A view switcher
    #   <%= astryx_component_segmented_control(label: "View mode", value: "grid") do |control| %>
    #     <% control.item(value: "grid", label: "Grid") %>
    #     <% control.item(value: "list", label: "List") %>
    #     <% control.item(value: "table", label: "Table") %>
    #   <% end %>
    # @example Icon-only segments, small
    #   <%= astryx_component_segmented_control(label: "View mode", value: "grid", size: :sm) do |control| %>
    #     <% control.item(value: "grid", label: "Grid", icon: :"layout-grid", label_hidden: true) %>
    #     <% control.item(value: "list", label: "List", icon: :list, label_hidden: true) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_segmented_control

      SIZES = %i[sm md lg].freeze
      LAYOUTS = %i[hug fill].freeze
      # The original's sizes on Poetry's toggle size axis.
      TOGGLE_SIZES = { sm: :sm, md: :default, lg: :lg }.freeze

      AGENT_RULES = [
        "Declare the segments in the block with control.item(value:, label:, ...); nothing else goes in it.",
        "label: names the control for assistive technology and is never shown; every item's label: names " \
        "its segment, shown unless label_hidden: true.",
        "Use it for two to five views or modes that are all visible at once; page navigation is tabs.",
        "A disabled control that needs a reason takes disabled_message:, never a tooltip wrapped round it."
      ].freeze

      requires_content "the segments: control.item(value:, label:) for each"

      use_stimulus do
        on :root do
          controller :"community--astryx-component-segmented-control" do
            register
            action :follow, on: :"poetry--core--roving-focus:entry"
          end
        end
      end

      option :label, :string, required: true, doc: "The control's accessible name (aria-label), never shown."
      option :value, :string, doc: "The selected segment's value."
      option :size, :symbol, default: :md, doc: "sm, md or lg: segments 24, 28 and 32px tall on a 2px track."
      option :layout, :symbol, default: :hug,
                               doc: "hug sizes the control to its segments, capped at its container; " \
                                    "fill stretches the segments equally across it."
      option :disabled, :boolean, default: false,
                                  doc: "Dims the control and blocks every choice; the selected segment keeps the Tab stop."
      option :disabled_message, :string, doc: "With disabled: true, why: a tooltip above the control on hover and focus."

      validates :size, inclusion: { in: SIZES }
      validates :layout, inclusion: { in: LAYOUTS }

      part "astryx-component-segmented-control",
           "Poetry's role=radiogroup toggle group on its tinted track; its ::after is the selected segment's pill. " \
           "With disabled_message: it is the tooltip's trigger and takes that slot",
           states: {
             "data-layout" => { condition: "always", values: LAYOUTS.map(&:to_s) },
             "data-size" => { condition: "Poetry's toggle size for sm, md and lg", values: %w[sm default lg] },
             "data-disabled" => "set when the whole control is disabled (aria-disabled=\"true\" beside it)"
           }
      part "astryx-component-segmented-control-icon", "A segment's icon box: 14, 16 or 18px by size"
      part "astryx-component-segmented-control-label", "A segment's visible label, cut with an ellipsis when narrow"

      # Declares one segment. value: is matched against the control's value:;
      # label: is its visible text, or its accessible name alone with
      # label_hidden: true; icon: is a Lucide name drawn before the label;
      # disabled: true takes it out of the choice.
      def item(value:, label:, icon: nil, label_hidden: false, disabled: false)
        raise ArgumentError, "astryx_component_segmented_control item needs a label:" if label.blank?

        segments << { value: value.to_s, label: label.to_s, icon:, label_hidden:, disabled: }
        nil
      end

      # Runs the block that declares the segments, and raises without one.
      # @api private
      def before_render
        content
        raise ArgumentError, "astryx_component_segmented_control needs at least one control.item" if segments.empty?
      end

      # Poetry's toggle group as the root, inside Poetry's tooltip when a
      # disabled control says why.
      # @api private
      def call
        return group(root_attributes.except("data-component")) unless reason?

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200,
                                                  content_class: "astryx-component-tooltip")) do |tooltip|
          tooltip.with_trigger(compose: true) { |wiring| group(merged_with(focus_within(wiring))) }
          disabled_message
        end
      end

      # The root's attributes: the layout, and the disabled state under the
      # caller's own.
      def root_attributes
        own = { "data-layout" => layout.to_s }
        own.merge!("aria-disabled" => "true", "data-disabled" => "") if disabled
        super(own)
      end

      private

      def segments = @segments ||= []

      def reason? = disabled && disabled_message.present?

      # The single toggle group with no gap between segments, wearing this
      # component's identity, slot, classes and wiring.
      def group(attrs)
        options = { type: :single, spacing: 0, value: value.presence, label:, size: TOGGLE_SIZES.fetch(size),
                    identity: self.class.component_title, **attrs.transform_keys(&:to_sym) }
        render(Poetry::Ui::ToggleGroup::Component.new(**options)) do |toggle|
          segments.each { |segment| toggle.with_item(**item_options(segment)) { item_content(segment) } }
          nil
        end
      end

      # The root's own attributes with the tooltip's trigger wiring: its id,
      # anchor and handlers, and its slot in place of this component's, since
      # the tooltip finds its trigger by that slot.
      def merged_with(wiring)
        Poetry::Core::HTML::Attributes.merged(root_attributes.except("data-component", "data-slot"), wiring)
      end

      # The radiogroup itself never takes focus: its segments do, so the
      # tooltip opens and closes on focus moving in and out of it.
      def focus_within(wiring)
        data = wiring[:data].dup
        data[:action] = data[:action].to_s.gsub(/(?<![\w-])focus->/, "focusin->").gsub(/(?<![\w-])blur->/, "focusout->")
        wiring.merge(data:)
      end

      # A disabled segment is marked with aria-disabled and kept out of the
      # arrows' path and the Tab order, so the group's controllers pass it
      # over. The selected segment keeps the Tab stop even when it is disabled
      # itself or the whole control is; its press is held back by the controller.
      def item_options(segment)
        options = { value: segment[:value] }
        options[:label] = segment[:label] if segment[:label_hidden]
        return options unless disabled || segment[:disabled]

        stop = segment[:value] == (disabled ? tab_stop_value : value.to_s)
        options.merge("aria-disabled" => "true", "data-disabled" => "", "tabindex" => stop ? "0" : "-1")
      end

      # The segment a disabled control keeps reachable: the selected one,
      # else the first.
      def tab_stop_value
        @tab_stop_value ||= segments.find { it[:value] == value.to_s }&.dig(:value) || segments.first[:value]
      end

      def item_content(segment)
        parts = []
        if segment[:icon]
          icon = render(Poetry::Ui::Icon::Component.new(name: segment[:icon]))
          parts << element_tag(:span, icon, **element_attributes(:icon))
        end
        parts << element_tag(:span, segment[:label], **element_attributes(:label)) unless segment[:label_hidden]
        safe_join(parts)
      end
    end
  end
end

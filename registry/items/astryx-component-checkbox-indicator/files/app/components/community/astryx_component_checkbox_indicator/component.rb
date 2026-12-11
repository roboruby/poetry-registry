# frozen_string_literal: true

module Community
  module AstryxComponentCheckboxIndicator
    # The checkbox's picture: a square box with a checkmark or an
    # indeterminate bar. It is decorative (aria-hidden, no role, no focus):
    # the control that hosts it keeps the input, the name and the state. A
    # block replaces the mark inside the box, as a spinner while a change is
    # pending.
    #
    # Adapted from Astryx's CheckboxIndicator (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Indicator/CheckboxIndicator.tsx and types.ts at v0.7.22.
    #
    # @example The three states, and a disabled box
    #   <%= astryx_component_checkbox_indicator(state: :unchecked) %>
    #   <%= astryx_component_checkbox_indicator(state: :checked) %>
    #   <%= astryx_component_checkbox_indicator(state: :indeterminate, size: :sm) %>
    #   <%= astryx_component_checkbox_indicator(state: :checked, disabled: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_checkbox_indicator

      STATES = %i[unchecked checked indeterminate].freeze
      SIZES = %i[sm md].freeze
      CHECK_PATH = "M8.5 2.5L4 7.5L1.5 5"

      AGENT_RULES = [
        "It is decorative: put the checked state (aria-checked, checked) and the name on the control, never on the indicator.",
        "md is 24px and sm is 20px; there is no other size.",
        "Put data-astryx-indicator-scope on an enabled row to tint the box on the row's hover."
      ].freeze

      option :state, :symbol, default: :unchecked, doc: "unchecked is an empty box, checked draws the check, indeterminate draws the bar."
      option :size, :symbol, default: :md, doc: "md is 24px, sm is 20px."
      option :disabled, :boolean, default: false, doc: "Dims the box to the disabled look. Purely visual: the control owns the disabled state."

      validates :state, inclusion: { in: STATES }
      validates :size, inclusion: { in: SIZES }

      part "astryx-component-checkbox-indicator", "The box. Carries data-state, data-size and data-disabled"
      part "astryx-component-checkbox-indicator-check", "The checkmark, drawn when the state is checked"
      part "astryx-component-checkbox-indicator-dash", "The bar, drawn when the state is indeterminate"

      # The box with its marks, or with the block's content in their place.
      # @api private
      def call
        element_tag(:span, content.presence || marks, **root_attributes({}))
      end

      # The root's attributes: hidden from assistive tech, with the state the
      # stylesheet reads.
      # @api private
      def root_attributes(attrs = {})
        attrs = attrs.merge("aria-hidden" => "true", "data-state" => state.to_s, "data-size" => size.to_s)
        attrs = attrs.merge("data-disabled" => "true") if disabled
        super(attrs)
      end

      private

      def marks
        safe_join([ check, element_tag(:span, "", "data-slot" => "astryx-component-checkbox-indicator-dash") ])
      end

      def check
        path = element_tag(:path, "", d: CHECK_PATH, stroke: "currentColor", "stroke-width" => "1.5", fill: "none",
                                      "stroke-linecap" => "round", "stroke-linejoin" => "round")
        element_tag(:svg, path, viewBox: "0 0 10 10", "data-slot" => "astryx-component-checkbox-indicator-check")
      end
    end
  end
end

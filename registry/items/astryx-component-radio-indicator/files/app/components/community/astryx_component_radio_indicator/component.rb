# frozen_string_literal: true

module Community
  module AstryxComponentRadioIndicator
    # The radio's picture: a circle that holds a filled dot when selected and
    # is an empty circle otherwise. It is decorative (aria-hidden, no role, no
    # focus): the control that hosts it keeps the input, the name and the
    # state. A block replaces the dot inside the circle, as a spinner while a
    # change is pending.
    #
    # Adapted from Astryx's RadioIndicator (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Indicator/RadioIndicator.tsx and types.ts at v0.7.22.
    #
    # @example Both states, a small one and a disabled one
    #   <%= astryx_component_radio_indicator(state: :unchecked) %>
    #   <%= astryx_component_radio_indicator(state: :checked) %>
    #   <%= astryx_component_radio_indicator(state: :checked, size: :sm) %>
    #   <%= astryx_component_radio_indicator(state: :unchecked, disabled: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_radio_indicator

      STATES = %i[unchecked checked].freeze
      SIZES = %i[sm md].freeze

      AGENT_RULES = [
        "It is decorative: put the checked state (aria-checked, checked) and the name on the control, never on the indicator.",
        "state is :checked or :unchecked; a radio has no indeterminate state.",
        "md is 24px and sm is 20px; there is no other size.",
        "Put data-astryx-indicator-scope on an enabled row to tint the circle on the row's hover."
      ].freeze

      option :state, :symbol, default: :unchecked, doc: "unchecked is an empty circle, checked draws the dot."
      option :size, :symbol, default: :md, doc: "md is 24px, sm is 20px."
      option :disabled, :boolean, default: false, doc: "Dims the circle to the disabled look. Purely visual: the control owns the disabled state."

      validates :state, inclusion: { in: STATES }
      validates :size, inclusion: { in: SIZES }

      part "astryx-component-radio-indicator", "The circle. Carries data-state, data-size and data-disabled"
      part "astryx-component-radio-indicator-dot", "The dot, drawn when the state is checked"

      # The circle with its dot, or with the block's content in the dot's place.
      # @api private
      def call
        element_tag(:span, content.presence || dot, **root_attributes({}))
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

      def dot
        element_tag(:span, "", "data-slot" => "astryx-component-radio-indicator-dot")
      end
    end
  end
end

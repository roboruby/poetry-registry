# frozen_string_literal: true

module Community
  module AstryxComponentCheckIndicator
    # The mark on a chosen option: a checkmark when chosen and nothing at all
    # when not, so a list shows no empty box beside every row. It is
    # decorative (aria-hidden, no role, no focus): the row that hosts it keeps
    # the state and the name. A block replaces the mark with a 16px slot that
    # stands where the checkmark would, in whatever state the row is in, so
    # swapping a dot or a spinner in does not move the row.
    #
    # Adapted from Astryx's CheckIndicator (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Indicator/CheckIndicator.tsx and types.ts at v0.7.22.
    #
    # @example A chosen row's mark, and a custom one
    #   <%= astryx_component_check_indicator(state: :checked) %>
    #   <%= astryx_component_check_indicator(state: :checked, disabled: true) %>
    #   <%= astryx_component_check_indicator { "+" } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_check_indicator

      STATES = %i[unchecked checked].freeze
      SIZES = %i[sm md].freeze

      AGENT_RULES = [
        "Unchecked draws nothing, not even a box: reserve the 16px column in the row's own layout if labels must line up.",
        "It is decorative: put the selected state (aria-selected, aria-checked) and the name on the row, never on the indicator.",
        "A block replaces the mark with a 16px slot in the accent colour, whatever the state; use it for a spinner or a dot."
      ].freeze

      option :state, :symbol, default: :unchecked, doc: "checked draws the checkmark; unchecked draws nothing."
      option :size, :symbol, default: :md, doc: "sm or md. Both draw the 16px glyph."
      option :disabled, :boolean, default: false, doc: "Dims the mark to the disabled look. Purely visual: the row owns the disabled state."

      validates :state, inclusion: { in: STATES }
      validates :size, inclusion: { in: SIZES }

      part "astryx-component-check-indicator", "The 16px box holding the checkmark or the block's content. Carries data-state, data-size and data-disabled"

      # The indicator: the mark in its box, or nothing when unchosen with no
      # custom mark.
      # @api private
      def call
        return if custom? ? false : state != :checked

        element_tag(:span, custom? ? content : render(Poetry::Ui::Icon::Component.new(name: :check)),
                    **root_attributes({}))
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

      def custom? = content.present?
    end
  end
end

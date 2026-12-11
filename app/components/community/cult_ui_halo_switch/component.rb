# frozen_string_literal: true

module Community
  module CultUiHaloSwitch
    # A toggle switch on a frosted pill with a soft gradient underglow:
    # Poetry's switch is the track, drawn as a 40 by 22 pill (34 by 18 with
    # size: :sm) with a round thumb that glides on a spring and a hit area
    # that reaches 44px tall for a finger. Poetry owns the role, the checked
    # state, the keyboard and the hidden input; this component draws the
    # pill shell round it and the colours of the track and thumb.
    #
    # Adapted from cult-ui's halo-switch (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The original
    # animates the thumb's transform; here the thumb's translate transitions
    # on a spring easing, so a toggle in the browser glides too.
    #
    # @example A named setting, off
    #   <%= cult_ui_halo_switch(id: "alerts", name: "alerts", label: "Alerts") %>
    # @example A checked small switch on a solid shell
    #   <%= cult_ui_halo_switch(id: "compact", name: "compact", label: "Compact mode", checked: true, size: :sm, translucent: false) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_switch

      SIZES = %i[default sm].freeze

      # The caller's attributes the root keeps; every other one rides on the switch.
      WRAPPER_KEYS = %w[class style].freeze

      AGENT_RULES = [
        "checked:, name:, value:, unchecked_value:, disabled:, required:, label: and every other keyword (id:, aria:, " \
        "data:) go to Poetry's switch; class: goes to the root. Give each switch an accessible name: label: or a " \
        "visible label whose for= is the switch's id:.",
        "The switch is Poetry's: a click or Space flips it and the thumb glides on a spring; nothing else is needed."
      ].freeze

      option :translucent, :boolean, default: true,
                                     doc: "A frosted shell with an underglow behind it; false paints the shell solid."
      option :size, :symbol, default: :default, doc: "default is 40 by 22; sm is 34 by 18."
      option :checked, :boolean, default: false, doc: "The server-rendered on state."
      option :name, :string, doc: "Names the hidden input, making the switch a form participant."
      option :value, :string, default: "1", doc: "Submitted when the switch is on. Ignored without name:."
      option :unchecked_value, :string, default: "0", doc: "Submitted when the switch is off. Ignored without name:."
      option :disabled, :boolean, default: false, doc: "Disables the switch."
      option :required, :boolean, default: false, doc: "Marks the switch required via aria-required."
      option :label, :string, doc: "The switch's accessible name, for one with no visible label."

      part "cult-ui-halo-switch", "The root: the pill holding the underglow and the shell",
           states: {
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-size" => { condition: "always - size:", values: SIZES.map(&:to_s) }
           }
      part "cult-ui-halo-switch-underglow", "The layer behind the shell, clipped to the pill, holding the glows"
      part "cult-ui-halo-switch-glow-warm", "The pink and violet glow rising from the bottom"
      part "cult-ui-halo-switch-glow-cool", "The blue glow falling from the top left"
      part "cult-ui-halo-switch-shell", "The bordered, shadowed pill the track sits in"
      part "switch", "Poetry's switch, its track and thumb restyled by this item"
      part "switch-thumb", "Poetry's thumb, gliding on a spring"

      # Raises for a size that is not one of SIZES.
      def before_render
        raise ArgumentError, "CultUiHaloSwitch size: must be one of #{SIZES.join(", ")}" unless SIZES.include?(size)
      end

      # The root: its state, and the caller's class and style (every other
      # attribute rides on the switch).
      def root_attributes
        attrs = super("data-translucent" => translucent.to_s, "data-size" => size.to_s)
        attrs.except(*(passed_keys - WRAPPER_KEYS))
      end

      private

      def passed_keys = @html_attributes.to_attributes.keys.map(&:to_s)

      def passed = @passed ||= @html_attributes.to_attributes.except(*WRAPPER_KEYS).symbolize_keys

      def shell_attributes
        element_attributes(:shell, { "class" => classnames(css(:shell), (css(:shell_translucent) if translucent)) })
      end

      def track
        render Poetry::Ui::Switch::Component.new(
          **passed, checked: checked, name: name, value: value, unchecked_value: unchecked_value, disabled: disabled,
          required: required, label: label, size: size, class: css(:track)
        )
      end
    end
  end
end

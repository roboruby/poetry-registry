# frozen_string_literal: true

module Community
  module LiquidGlassSwitch
    # An on/off switch whose knob swells into a clear lens of glass while it
    # crosses the track: the track is drawn flat, filling with colour as the
    # knob reaches the end, and the lens over it bends what it covers, lights
    # its rim towards the pointer and grows while it is held or travelling.
    # Tap it to flip it, or hold the knob and drag it across; a quick flick
    # goes the way it was flicked. The label and an optional description sit
    # beside it, and a click on either toggles it.
    #
    # The control is Poetry's switch: a button[role=switch] that carries the
    # state in aria-checked and, with name:, the hidden checkbox and Rails'
    # hidden off value that submit it ("1" and "0"). The server renders
    # Poetry's track and thumb, which is the look until the glass has drawn
    # and the whole look without WebGL2. A Stimulus controller draws the
    # track and the glass knob into a canvas over the control (one WebGL2
    # context for the page) and, once it has drawn, marks the root
    # data-liquid-glass-switch-ready: the item's stylesheet then clears
    # Poetry's track and thumb and the canvas is the look.
    #
    # Adapted from Liquid Glass's Switch (MIT, Copyright (c) 2026 Bilal
    # Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass, with its
    # useGlassCanvas drawn through the liquid-glass-liquid-glass item's
    # glass_canvas module.
    #
    # @example The original's docs demo
    #   <%= liquid_glass_switch(name: "notifications", label: "Notifications", description: "Banners and sounds", checked: true) %>
    # @example A green track, a large switch with its label on the left
    #   <%= liquid_glass_switch(label: "Wi-Fi", color: "#34c759", size: :lg, label_side: :left, checked: true) %>
    #   <%= liquid_glass_switch(size: :sm, "aria-label": "Dark mode") %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_switch

      SIZES = { sm: 22, md: 28, lg: 36 }.freeze
      SIDES = %i[left right].freeze

      AGENT_RULES = [
        "checked: defaults to false, as the original's does: a form passes checked: from its record.",
        "Give it name: to submit it with a form (\"1\" when on, \"0\" when off); a disabled switch submits nothing.",
        "label: names it and sits beside it; with label: blank, pass aria: { label: } (or \"aria-label\":), which goes to the control.",
        "color: is the track while on, any CSS colour or var(); unset, it is the theme's primary."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--liquid-glass-switch" do
            register
            value :height, from: :height_px
            value :color, from: :color, if: :color?
            value :lens_scale, from: :lens_scale_amount
            value :refraction, from: :refraction_amount
            value :knob_bounce, from: :knob_bounce_amount
          end
        end
        on :canvas do
          controller(:"community--liquid-glass-switch") { target :canvas }
        end
      end

      option :checked, :boolean, default: false, doc: "On when rendered."
      option :label, :string, doc: "The text beside the switch, which names it; blank renders the switch alone."
      option :description, :string, doc: "A second, quieter line under the label, which describes the switch."
      option :name, :string, doc: "The form name: present renders the hidden inputs that submit it."
      option :value, :string, default: "1", doc: "What the switch submits when on."
      option :size, :symbol, default: :md, doc: ":sm, :md or :lg: a track 22, 28 or 36 px tall."
      option :label_side, :symbol, default: :right, doc: ":right or :left: which side of the switch the label sits on."
      option :color, :string, doc: "The track while on: any CSS colour or var() (the theme's primary when unset)."
      option :disabled, :boolean, default: false, doc: "Dims it to 40% and stops it toggling; it submits nothing."
      option :lens_scale, :float, default: 1.55, doc: "Size of the travelling lens relative to the resting knob."
      option :refraction, :float, default: 26, doc: "How far the lens bends the track."
      option :knob_bounce, :float, default: 0.3, doc: "How much the knob overshoots as it settles."
      option :id, :string, doc: "The control's DOM id, which the label points at."

      validates :size, inclusion: { in: SIZES.keys }
      validates :label_side, inclusion: { in: SIDES }

      part "liquid-glass-switch", "The row: the switch and its label",
           states: {
             "data-size" => { condition: "always - size:", values: SIZES.keys.map(&:to_s) },
             "data-label-side" => { condition: "always - label_side:", values: SIDES.map(&:to_s) },
             "data-disabled" => { condition: "set when disabled: is", values: %w[true] },
             "data-default-fill" => { condition: "set when color: is not: the dark scheme's on knob takes primary-foreground" },
             "data-liquid-glass-switch-ready" => { condition: "once the glass has drawn: Poetry's track and thumb give way to the canvas" }
           },
           vars: {
             "--liquid-glass-switch-fill" => "The track while on: color:, else the theme's primary",
             "--liquid-glass-switch-knob" => "The knob's centre: white, or primary-foreground on a default-filled switch that is on in the dark scheme",
             "--liquid-glass-switch-knob-edge" => "The knob's edge: a step towards the foreground from the centre when the centre is not white"
           }
      part "liquid-glass-switch-box", "Holds Poetry's switch, its hidden inputs and the canvas; the glass's host"
      part "liquid-glass-switch-canvas", "The canvas the track and the glass knob are drawn in"
      part "liquid-glass-switch-label", "The label pointing at the switch"
      part "liquid-glass-switch-text", "The label's text, which names the switch"
      part "liquid-glass-switch-description", "The description under the label, which describes the switch"

      # The row's size, side and disabled flag, for the stylesheet. Every
      # aria-* attribute passed in goes to the control instead.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-label-side" => side_name }
        attrs["data-disabled"] = "true" if disabled
        attrs["data-default-fill"] = "" unless color?
        super(attrs).except(*aria_keys)
      end

      # The control's id, the label's for.
      def control_id = @control_id ||= id.presence || poetry_instance_id("liquid-glass-switch")

      # The label text's id, the control's aria-labelledby.
      def label_id = "#{control_id}-label"

      # The description's id, the control's aria-describedby.
      def description_id = "#{control_id}-description"

      private

      def height_px = SIZES.fetch(size.to_sym, SIZES[:md])

      def side_name = label_side.to_s

      def lens_scale_amount = lens_scale.to_f.positive? ? lens_scale.to_f : 1.55

      def refraction_amount = refraction.to_f

      def knob_bounce_amount = knob_bounce.to_f

      def color? = color.present?

      def labelled? = label.present?

      def described? = labelled? && description.present?

      # The aria-* attributes passed to the helper.
      def aria_keys = @html_attributes.to_attributes.keys.map(&:to_s).grep(/\Aaria-/)

      # Poetry's switch at the track's size, named by the label (or the
      # caller's aria-label) and described by the description.
      def switch_options
        passed = @html_attributes.to_attributes.slice(*aria_keys)
        own = { "aria-labelledby" => (label_id if labelled?), "aria-describedby" => (description_id if described?) }.compact
        attrs = Poetry::Core::HTML::Attributes.merged(passed, own).symbolize_keys
        { id: control_id, checked: checked == true, name: name.presence, value: value, disabled: disabled,
          class: classnames(css(:control), css(:"control_#{size}")), **attrs }
      end
    end
  end
end

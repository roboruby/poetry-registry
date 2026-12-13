# frozen_string_literal: true

module Community
  module LiquidGlassCheckbox
    # A checkbox under a cap of clear glass: a recessed box that fills with
    # colour and draws its check as it is ticked, under a lens a little
    # larger than the box that bends it, catches the light on its rim and
    # swells while pressed. The label and an optional description sit
    # beside it, and a click on either toggles it.
    #
    # The control is Poetry's checkbox: a button[role=checkbox] that carries
    # the state in aria-checked and, with name:, the hidden checkbox and
    # Rails' hidden unchecked value that submit it ("1" and "0"). The server
    # renders Poetry's box, its border, fill and check, which is the look
    # until the glass has drawn and the whole look without WebGL2. A
    # Stimulus controller draws the well, the fill, the check and the glass
    # cap into a canvas over the box (one WebGL2 context for the page) and,
    # once it has drawn, marks the root data-liquid-glass-checkbox-ready:
    # the item's stylesheet then clears the box and the canvas is the look.
    #
    # Adapted from Liquid Glass's Checkbox (MIT, Copyright (c) 2026 Bilal
    # Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass, with
    # its useGlassCap drawn through the liquid-glass-liquid-glass item's
    # glass_canvas module.
    #
    # @example The original's docs demo, in a form
    #   <%= liquid_glass_checkbox(name: "remember_device", label: "Remember this device") %>
    #   <%= liquid_glass_checkbox(name: "circle", label: "Circle", shape: :circle, checked: false) %>
    # @example A green box with a description, and a large one alone
    #   <%= liquid_glass_checkbox(label: "Email me", description: "At most once a week.", color: "#34c759") %>
    #   <%= liquid_glass_checkbox(size: :lg, "aria-label": "Select all rows") %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_checkbox

      SHAPES = %i[rounded circle].freeze
      # The box's side in px, by size.
      SIZES = { sm: 18, md: 22, lg: 28 }.freeze

      AGENT_RULES = [
        "checked: defaults to true, as the original's does: a form passes checked: from its record.",
        "Give it name: to submit it with a form (\"1\" when checked, \"0\" when not); a disabled checkbox submits nothing.",
        "label: names it and sits beside it; with label: blank, pass aria: { label: } (or \"aria-label\":), which goes to the control.",
        "color: is any CSS colour or var() and takes a white check; unset, the fill is the theme's primary and the check primary-foreground."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--liquid-glass-checkbox" do
            register
            value :box, from: :box_px
            value :shape, from: :shape_name
            value :swell, from: :swell_amount
            value :color, from: :color, if: :color?
          end
        end
        on :canvas do
          controller(:"community--liquid-glass-checkbox") { target :canvas }
        end
      end

      option :checked, :boolean, default: true, doc: "Checked when rendered (the original's default is true)."
      option :label, :string, doc: "The text beside the box, which names it; blank renders the box alone."
      option :description, :string, doc: "A second, quieter line under the label, which describes the checkbox."
      option :name, :string, doc: "The form name: present renders the hidden inputs that submit it."
      option :value, :string, default: "1", doc: "What the checkbox submits when checked."
      option :shape, :symbol, default: :rounded, doc: ":rounded (corners at 30% of the box) or :circle."
      option :size, :symbol, default: :md, doc: ":sm, :md or :lg: a box of 18, 22 or 28 px."
      option :color, :string, doc: "The fill while checked: any CSS colour or var() (the theme's primary when unset)."
      option :disabled, :boolean, default: false, doc: "Dims it to 40% and stops it toggling; it submits nothing."
      option :swell, :float, default: 1.18, doc: "How much the glass cap grows while pressed."
      option :id, :string, doc: "The control's DOM id, which the label points at."

      validates :shape, inclusion: { in: SHAPES }
      validates :size, inclusion: { in: SIZES.keys }

      part "liquid-glass-checkbox", "The row: the box and its label",
           states: {
             "data-shape" => { condition: "always - shape:", values: SHAPES.map(&:to_s) },
             "data-size" => { condition: "always - size:", values: SIZES.keys.map(&:to_s) },
             "data-disabled" => { condition: "set when disabled: is", values: %w[true] },
             "data-color" => { condition: "set when color: is: the check turns white" },
             "data-liquid-glass-checkbox-ready" => { condition: "once the glass has drawn: Poetry's box gives way to the canvas" }
           },
           vars: {
             "--liquid-glass-checkbox-fill" => "The fill while checked: color:, else the theme's primary",
             "--liquid-glass-checkbox-mark" => "The check: the theme's primary-foreground, white with color:"
           }
      part "liquid-glass-checkbox-box", "Holds Poetry's checkbox, its hidden inputs and the canvas; the glass's host"
      part "liquid-glass-checkbox-canvas", "The canvas the well, the fill, the check and the glass cap are drawn in"
      part "liquid-glass-checkbox-label", "The label pointing at the checkbox"
      part "liquid-glass-checkbox-text", "The label's text, which names the checkbox"
      part "liquid-glass-checkbox-description", "The description under the label, which describes the checkbox"

      # The row's shape, size, disabled flag and own colour, for the
      # stylesheet. Every aria-* attribute passed in goes to the control
      # instead.
      def root_attributes
        attrs = { "data-shape" => shape_name, "data-size" => size.to_s }
        attrs["data-disabled"] = "true" if disabled
        attrs["data-color"] = "" if color?
        super(attrs).except(*aria_keys)
      end

      # The control's id, the label's for.
      def control_id = @control_id ||= id.presence || poetry_instance_id("liquid-glass-checkbox")

      # The label's text's id, the control's aria-labelledby.
      def label_id = "#{control_id}-label"

      # The description's id, the control's aria-describedby.
      def description_id = "#{control_id}-description"

      private

      def box_px = SIZES.fetch(size.to_sym, SIZES[:md])

      def shape_name = shape.to_s

      def swell_amount = swell.to_f.positive? ? swell.to_f : 1.18

      def color? = color.present?

      def labelled? = label.present?

      def described? = labelled? && description.present?

      # The aria-* attributes passed to the helper.
      def aria_keys = @html_attributes.to_attributes.keys.map(&:to_s).grep(/\Aaria-/)

      # Poetry's checkbox at the box's size and corners, named by the label
      # (or the caller's aria-label) and described by the description.
      def checkbox_options
        passed = @html_attributes.to_attributes.slice(*aria_keys)
        own = { "aria-labelledby" => (label_id if labelled?), "aria-describedby" => (description_id if described?) }.compact
        attrs = Poetry::Core::HTML::Attributes.merged(passed, own).symbolize_keys
        { id: control_id, checked: checked == true, name: name.presence, value: value, disabled: disabled,
          class: classnames(css(:control), css(:"control_#{size}"), css(:"control_#{shape_name}")), **attrs }
      end
    end
  end
end

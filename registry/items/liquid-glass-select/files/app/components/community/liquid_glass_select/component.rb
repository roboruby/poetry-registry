# frozen_string_literal: true

module Community
  module LiquidGlassSelect
    # A select whose list is one body of liquid glass with its button:
    # Poetry's select under a label, its trigger a pill of clear glass and
    # its list a pane of frosted glass as wide as the button. Opened, the
    # list swells out of the whole button and holds on by a neck that thins
    # and snaps, the options arriving one after another; closing plays the
    # same motion backwards.
    #
    # The server renders Poetry's select, finished: the label, the button
    # showing the chosen option (or the placeholder), and the hidden native
    # select that submits the value under name:. A Stimulus controller loads
    # the core's popup (glass_popup.js) and plays its opening and closing on
    # Poetry's own open state. Poetry owns the behaviour: the keyboard,
    # typeahead, focus, placement, ARIA and the form.
    #
    # Adapted from Liquid Glass's GlassSelect (MIT, Copyright (c) 2026 Bilal
    # Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    # The glass is liquid-glass-liquid-glass's popup.
    #
    # @example A delivery speed, the closed option disabled
    #   <%= liquid_glass_select(label: "Delivery", placeholder: "Choose a speed", name: "delivery",
    #                           options: [ { value: "standard", label: "Standard" },
    #                                      { value: "express", label: "Express" },
    #                                      { value: "pickup", label: "Pickup", disabled: true } ]) %>
    # @example Chosen already, at the quick tempo
    #   <%= liquid_glass_select(label: "Return window", value: "30", tempo: :quick,
    #                           options: [ { value: "14", label: "14 days" }, { value: "30", label: "30 days" } ]) %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_select

      IDENTIFIER = "community--liquid-glass-select"
      TEMPOS = %i[default quick].freeze

      AGENT_RULES = [
        "Give it label: and options: [{ value:, label:, disabled: }]; name: submits the value with a form.",
        "Options are values. A list of actions is liquid_glass_dropdown_menu, not this.",
        "The button is clear glass: put something behind it to bend (a pattern, an image), as the demo does.",
        "Listen for poetry:select:change (detail: value, label, previous), which bubbles from it."
      ].freeze

      use_stimulus do
        on :root do
          controller IDENTIFIER.to_sym do
            register
            value :tempo, from: :tempo_name, if: :tempo
          end
        end
      end

      option :label, :string, doc: "The field's label, above the button, which names it."
      option :options, ActiveModel::Type::Value.new, default: [].freeze,
                                                     doc: "The choices, in order: { value:, label:, disabled: } hashes."
      option :value, :string, doc: "The chosen option's value; left out, default_value:, else nothing is chosen."
      option :default_value, :string, doc: "The option chosen at first when value: is left out."
      option :placeholder, :string, doc: "Shown on the button while nothing is chosen."
      option :name, :string, doc: "The form field the value is submitted under (Poetry's hidden native select)."
      option :disabled, :boolean, default: false, doc: "Dims the button to 40% and stops it opening."
      option :tempo, :symbol, doc: ":quick opens it in 250 ms and closes it in 200; :default, or the page's tempo when unset."
      option :id, :string, doc: "The button's DOM id, which the label points at."

      validates :tempo, inclusion: { in: TEMPOS }, allow_nil: true

      part "liquid-glass-select", "The field: the label above Poetry's select (16rem wide unless class: says otherwise)"

      # The label above Poetry's select, whose trigger is the glass's anchor and whose list is its surface.
      # @api private
      def call
        raise ArgumentError, "liquid_glass_select needs label:, which names it" if label.blank?
        raise ArgumentError, "liquid_glass_select needs options: [{ value:, label: }]" if rows.empty?

        element_tag(:div, **root_attributes) do
          safe_join([ label_tag, select_tag ])
        end
      end

      private

      def tempo_name = tempo.to_s

      # The button's id: the caller's, or one made for this select. The label points at it.
      def trigger_id = @trigger_id ||= id.presence || poetry_instance_id("liquid-glass-select")

      # The options as hashes with symbol keys, each with a value, a label and a disabled flag.
      def rows
        @rows ||= Array(options).map do |given|
          row = given.to_h.symbolize_keys
          { value: row[:value].to_s, label: row.fetch(:label, row[:value]).to_s, disabled: row[:disabled] == true }
        end
      end

      def chosen = value.nil? ? default_value : value

      def label_tag
        render(Poetry::Ui::Label::Component.new(for_id: trigger_id, class: css(:label)).with_content(label))
      end

      # Poetry's select: the glass trigger, and each option a row of the glass list.
      def select_tag
        select = Poetry::Ui::Select::Component.new(
          id: trigger_id, name: name.presence, value: chosen, placeholder: placeholder.presence, disabled: disabled,
          side_offset: 12, trigger_class: css(:trigger), content_class: css(:content)
        )
        render(select) do |list|
          rows.each { |row| list.with_item(value: row[:value], disabled: row[:disabled], class: css(:item)) { row[:label] } }
          nil
        end
      end
    end
  end
end

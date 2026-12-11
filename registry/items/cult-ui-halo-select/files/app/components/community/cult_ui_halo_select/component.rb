# frozen_string_literal: true

module Community
  module CultUiHaloSelect
    # A select on a gradient rim: Poetry's select, its trigger a pill with
    # a raised thumb at its end, in a 1px frame that three blurred blobs
    # travel along the bottom of. The list opens over the trigger with the
    # chosen option on the trigger's text, its options blurring in one
    # after another, and the chevron turns while it is open. A pick spells
    # the label in glyph by glyph and shows a check in the thumb for a
    # moment; loading: shows a spinner and holds the trigger disabled and
    # busy. The rim brightens while the trigger has focus or the list is
    # open. translucent: frosts the trigger over two soft glows.
    #
    # Adapted from cult-ui's halo-select (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example An environment picker
    #   <%= cult_ui_halo_select(id: "environment", name: "environment", placeholder: "Choose environment",
    #                           translucent: true, "aria-label": "Environment",
    #                           items: [{ value: "prod", label: "Production" }, { value: "staging", label: "Staging" },
    #                                   { value: "preview", label: "Preview", disabled: true }]) %>
    # @example Buttons that command it by its id
    #   <%= poetry_button(command: "--load", commandfor: "environment", value: 2000) { "Simulate load" } %>
    #   <%= poetry_button(command: "--clear", commandfor: "environment") { "Clear selection" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_select

      CONTROLLER = :"community--cult-ui-halo-select"
      # The caller's attributes the root keeps; every other one rides on Poetry's select.
      WRAPPER_KEYS = %w[class style].freeze
      # The value of the one row an empty list shows, which cannot be chosen.
      EMPTY_VALUE = "cult-ui-halo-select-empty"

      AGENT_RULES = [
        "items: is a list of hashes with value:, label: and disabled:; an empty list shows empty_text: in the open " \
        "list. value: is the chosen option's value.",
        "Name it: id: with a poetry_label whose for_id is the id, or aria-label:. id: is the trigger's id, and the id " \
        "buttons command it through (commandfor:, command: \"--load\", \"--ready\" or \"--clear\").",
        "loading: true is the busy state the server renders: the spinner, the trigger disabled and aria-busy.",
        "name:, required: and every other keyword go to Poetry's select underneath; class: goes to the root."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :loading
            value :disabled
            value :selection_flash
            action :changed, on: :"poetry:select:change"
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :overlay do
          controller(CONTROLLER) { target :overlay }
        end
      end

      option :items, ActiveModel::Type::Value.new, default: [].freeze,
                                                   doc: "The options, in order: hashes of value:, label: and " \
                                                        "disabled: (true for one that cannot be picked)."
      option :value, :string, doc: "The chosen option's value; its label shows on the trigger."
      option :name, :string, doc: "The form field name, carried by Poetry's hidden native select."
      option :id, :string,
             doc: "The trigger's id: a label's for_id points at it, and buttons command the select through it."
      option :placeholder, :string, default: "Select an option", doc: "Shown on the trigger until an option is chosen."
      option :empty_text, :string, default: "No options.", doc: "The message the open list shows when items: is empty."
      option :translucent, :boolean, default: false,
                                     doc: "A frosted trigger over two soft glows; false is a solid fill."
      option :loading, :boolean, default: false,
                                 doc: "Shows the spinner in the thumb and holds the trigger disabled and busy."
      option :selection_flash, :boolean, default: true,
                                         doc: "A pick shows a check in the thumb for 560ms before the chevron returns."
      option :disabled, :boolean, default: false, doc: "Disables the trigger and the hidden native select."

      part "cult-ui-halo-select", "The root: the state the rim, the trigger and the thumb read; the controller rides here",
           states: {
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-trailing" => { condition: "always - what the thumb shows", values: %w[chevron check spinner] },
             "data-staggering" => "a pick's label is being spelled in over the value (bare, set by the controller)"
           }
      part "cult-ui-halo-select-frame", "The 1px frame the rim shows through"
      part "cult-ui-halo-select-rim", "The rim layer, clipped to the frame's inner round"
      part "cult-ui-halo-select-glows", "The two soft radial glows, there while translucent"
      part "cult-ui-halo-select-glow-warm", "The pink glow rising from the bottom"
      part "cult-ui-halo-select-glow-cool", "The blue glow falling from the top left"
      part "cult-ui-halo-select-glow", "The rim's bottom half, holding the blobs: brighter while active"
      part "cult-ui-halo-select-blob-primary", "The widest blob, travelling over 6 seconds"
      part "cult-ui-halo-select-blob-secondary", "The warm blob, travelling over 5 seconds"
      part "cult-ui-halo-select-blob-tertiary", "The cool blob, travelling over 4 seconds"
      part "cult-ui-halo-select-overlay", "The pick's label spelled in over the value (aria-hidden)"
      part "cult-ui-halo-select-glyph", "One glyph of the spelled label, written by the controller"
      part "cult-ui-halo-select-indicator", "The thumb at the trigger's end (aria-hidden)"
      part "cult-ui-halo-select-thumb", "The thumb's raised square"
      part "cult-ui-halo-select-spinner", "The spinner, shown while loading"
      part "cult-ui-halo-select-spinner-turn", "The spinner's turning glyph"
      part "cult-ui-halo-select-check", "The check, shown for a moment after a pick"
      part "cult-ui-halo-select-chevron", "The chevron, shown at rest"
      part "cult-ui-halo-select-chevron-turn", "The chevron's glyph, turned while the list is open"
      part "cult-ui-halo-select-item-label", "An option's label, blurring in when the list opens"
      part "cult-ui-halo-select-empty", "The message of an empty list"

      # The root: its state, and the caller's class and style (every other
      # attribute rides on Poetry's select).
      def root_attributes
        attrs = super(
          "data-translucent" => translucent.to_s,
          "data-trailing" => loading ? "spinner" : "chevron"
        )
        attrs.except(*(passed_keys - WRAPPER_KEYS))
      end

      private

      def passed_keys = @html_attributes.to_attributes.keys.map(&:to_s)

      def passed = @passed ||= @html_attributes.to_attributes.except(*WRAPPER_KEYS).symbolize_keys

      def select_options
        passed.merge(
          id: id.presence, name: name.presence, value: value.presence, placeholder: placeholder.presence,
          disabled: disabled || loading, align_item_with_trigger: entries.any?, side_offset: 6,
          trigger_class: classnames(css(:trigger), (css(:trigger_translucent) if translucent)),
          content_class: css(:content)
        ).compact
      end

      def entries
        @entries ||= Array(items).map do |item|
          item = item.to_h.symbolize_keys
          { value: item[:value].to_s, label: (item[:label] || item[:value]).to_s, disabled: item[:disabled] ? true : false }
        end
      end

      def glows
        element_tag(:div, safe_join([
                      element_tag(:div, "", **element_attributes(:glow_warm)),
                      element_tag(:div, "", **element_attributes(:glow_cool))
                    ]), **element_attributes(:glows))
      end

      def spinner_svg
        content_tag(:svg, safe_join([
                                      tag.circle(class: css(:spinner_track), cx: 12, cy: 12, r: 9, fill: "none",
                                                 stroke: "currentColor", "stroke-width": 2.25),
                                      tag.circle(cx: 12, cy: 12, r: 9, fill: "none", stroke: "currentColor",
                                                 "stroke-dasharray": "14 42", "stroke-linecap": "round",
                                                 "stroke-width": 2.25)
                                    ]),
                    class: css(:spinner_icon), viewBox: "0 0 24 24", "aria-hidden": "true", focusable: "false")
      end

      def icon(name)
        render(Poetry::Ui::Icon::Component.new(name: name, class: css(:icon)))
      end
    end
  end
end

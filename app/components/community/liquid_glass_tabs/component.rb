# frozen_string_literal: true

module Community
  module LiquidGlassTabs
    # A segmented control whose selection slides as a lens of liquid glass:
    # the selected option rests on a flat pill, and when the selection
    # changes the pill leaves it, swells into clear glass that bends and
    # magnifies the labels it passes, and settles as a flat pill on the new
    # option. Press and hold, and the glass opens where the press lands;
    # drag it and let go to choose.
    #
    # It behaves as Poetry's radio group: a radiogroup with one tab stop,
    # arrow keys that move the selection, and a hidden radio beside each
    # option so name: submits the selected value with the form around it.
    # The server renders the finished control (the selected option holds
    # the pill, its label in the foreground colour). Poetry's radio group
    # controller keeps the state; the item's Stimulus controller moves the
    # pill into the option it lands on and draws the lens into the canvas
    # at the control's start (one WebGL2 context for the page). Without
    # WebGL2 or with reduced motion, the pill simply jumps.
    #
    # Adapted from Liquid Glass's GlassTabs and GlassLens (MIT, Copyright
    # (c) 2026 Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass:
    # its lens is ported as a module beside the controller, over the
    # liquid-glass-liquid-glass item's engine.
    #
    # @example The range picker of the original's docs
    #   <%= liquid_glass_tabs(label: "Range", value: "week", options: [
    #         { value: "day", label: "Day" }, { value: "week", label: "Week" }, { value: "month", label: "Month" }
    #       ]) %>
    # @example Stacked, large, with icons, submitting under a name
    #   <%= liquid_glass_tabs(label: "Tools", name: "tool", value: "select", orientation: :vertical, size: :lg, options: [
    #         { value: "select", label: "Select", icon: :"mouse-pointer-2" },
    #         { value: "crop", label: "Crop", icon: :crop }
    #       ]) %>
    # @example Each option commands a rolling number (the kit's counter)
    #   <%= Community::LiquidGlassLiquidGlass::Component.counter(52.1, id: "distance", locales: "en-US") %>
    #   <%= liquid_glass_tabs(label: "Range", value: "week", options: [
    #         { value: "day", label: "Day", html: { command: "--set", commandfor: "distance", value: 8.4 } },
    #         { value: "week", label: "Week", html: { command: "--set", commandfor: "distance", value: 52.1 } }
    #       ]) %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_tabs

      IDENTIFIER = "community--liquid-glass-tabs"
      SIZES = %i[sm md lg].freeze
      ORIENTATIONS = %i[horizontal vertical].freeze
      # The keys an option takes; html: are its button's own attributes.
      OPTION_KEYS = %i[value label icon aria_label html].freeze

      AGENT_RULES = [
        "options: is an array of { value:, label: } hashes (icon: a Lucide name, aria_label: for an icon alone); " \
        "two to five short options.",
        "Name the group with label: (or aria: { labelledby: }): an unnamed radiogroup fails the audit.",
        "It switches a view or a range in place; to move between pages use links, for a long list use a select.",
        "name: submits the selected value with the form around it; selecting dispatches poetry:radio-group:change " \
        "(detail: value, previous) on the root.",
        "highlight_class: replaces the resting pill's colour classes; its background is the lens's colour."
      ].freeze

      use_stimulus do
        on :root do
          controller :"poetry--core--radio-group" do
            register
            value :value, from: :value_string, if: :value?
            # Selection follows focus: the entry fires on arrow keys only, never on Tab.
            action :entry_check, on: event(:roving_focus, :entry)
          end
          behavior :roving_focus, orientation: "both", loop: true
          controller :"community--liquid-glass-tabs" do
            register
            value :orientation, from: :orientation_name
            action :entered, on: event(:roving_focus, :entry)
            action :morphed, on: :"turbo:morph-element"
          end
        end
        on :lens do
          controller(:"community--liquid-glass-tabs") { target :lens }
        end
        on :spare do
          controller(:"community--liquid-glass-tabs") { target :spare }
        end
        on :option do
          controller(:"poetry--core--radio-group") { action :check, on: :click }
        end
        on :input do
          controller(:"poetry--core--radio-group") { target :input }
        end
      end

      option :options, ActiveModel::Type::Value.new, default: -> { [] },
                                                     doc: "The segments: { value:, label:, icon:, aria_label:, html: } " \
                                                          "hashes. icon: is a Lucide name; aria_label: names an icon " \
                                                          "alone; html: are the option's button attributes " \
                                                          "(command:, commandfor: and value: point it at another element)."
      option :value, :string, doc: "The selected option's value; none selected when blank."
      option :label, :string, doc: "The group's accessible name (aria-label); required unless aria-labelledby is given."
      option :name, :string, doc: "Submits the selected value under this name with the form around it."
      style :size, default: :md, required: true, variants: SIZES,
                   doc: ":sm, :md or :lg: segments 28, 32 or 40 px tall."
      style :orientation, default: :horizontal, required: true, variants: ORIENTATIONS,
                          doc: ":horizontal (side by side) or :vertical (stacked, the lens dragged up and down)."
      option :highlight_class, :string,
             doc: "Classes of the resting pill, replacing its colour; its background is the lens's colour."

      part "liquid-glass-tabs", "The radiogroup: the track, one tab stop, the glass's host",
           states: {
             "data-liquid-glass-host" => { condition: "always - marks the glass's host" },
             "data-liquid-glass-moving" => { condition: "while the lens shows: the flat pill hides" },
             "data-liquid-glass-traveling" => { condition: "while the lens is clear glass: the selected label " \
                                                           "reads as unselected" }
           },
           vars: { "--liquid-glass-tabs-raised" => "The resting pill in the dark scheme" }
      part "liquid-glass-tabs-lens", "The canvas the lens is drawn in, placed and sized by the controller"
      part "liquid-glass-tabs-highlight", "The resting pill, inside the selected option; its colour is the lens's"
      part "liquid-glass-tabs-icon", "An option's icon"
      part "liquid-glass-tabs-label", "An option's label"
      part "liquid-glass-tabs-input", "The hidden radio beside each option, which a form submits"

      # Raises without options, with a duplicate or missing value, an unknown
      # key, an icon alone without aria_label:, or no name for the group.
      # @api private
      def before_render
        raise ArgumentError, "liquid_glass_tabs needs options: [{ value:, label: }, ...]" if segments.empty?
        return if named?

        raise ArgumentError, "liquid_glass_tabs needs label: (or aria-labelledby): it names the radiogroup"
      end

      # The radiogroup: its name, its axis and the glass's host marker.
      def root_attributes
        attrs = { "role" => "radiogroup", "aria-orientation" => orientation_name, "data-liquid-glass-host" => "" }
        attrs["aria-label"] = label if label.present?
        super(attrs)
      end

      # The options, checked: each a Segment.
      # @api private
      def segments
        @segments ||= begin
          seen = Set.new
          Array(options).map do |given|
            option = given.to_h.transform_keys(&:to_sym)
            unknown = option.keys - OPTION_KEYS
            raise ArgumentError, "liquid_glass_tabs option keys: #{OPTION_KEYS.join(", ")} (not #{unknown.join(", ")})" if unknown.any?

            key = option[:value].to_s
            raise ArgumentError, "liquid_glass_tabs: every option needs a value:" if key.empty?
            raise ArgumentError, "liquid_glass_tabs: the value #{key.inspect} is there twice" unless seen.add?(key)
            if option[:label].blank? && option[:aria_label].blank?
              raise ArgumentError, "liquid_glass_tabs: the option #{key.inspect} shows no label: give it aria_label:"
            end

            Segment.new(key, option[:label], option[:icon], option[:aria_label], option[:html].to_h)
          end
        end
      end

      # The option the server shows selected, or nil.
      # @api private
      def selected = @selected ||= segments.find { _1.value == value.to_s }

      # One option's button: a radio of Poetry's radio group (its slot, value
      # and checked pair, the tab stop) with the option's own attributes.
      # @api private
      def option_attributes(segment)
        on = segment.equal?(selected)
        own = { "type" => "button", "role" => "radio", "data-slot" => "radio-group-item",
                "data-poetry-collection-item" => "", "data-value" => segment.value,
                "aria-checked" => on.to_s, (on ? "data-checked" : "data-unchecked") => "",
                "tabindex" => tab_stop?(segment) ? "0" : "-1", "aria-label" => segment.aria_label.presence,
                "class" => classnames(css(:option), css(:"option_#{size}")) }.compact
        Poetry::Core::HTML::Attributes.merged(element_attributes(:option, own), segment.html).symbolize_keys
      end

      # The resting pill: its shape, and its colour (highlight_class: or the dictionary's).
      # @api private
      def highlight_attributes
        element_attributes(:highlight, { "aria-hidden" => "true", "data-liquid-glass-highlight" => "",
                                         "class" => classnames(css(:highlight), highlight_class.presence || css(:highlight_color)) })
      end

      # The hidden radio a form reads, beside its option.
      # @api private
      def input_attributes(segment)
        element_attributes(:input, { "type" => "radio", "name" => name.presence, "value" => segment.value,
                                     "checked" => segment.equal?(selected), "aria-hidden" => "true",
                                     "tabindex" => "-1" }.compact)
      end

      # An option's Lucide icon.
      # @api private
      def icon_for(segment) = helpers.poetry_icon(name: segment.icon.to_sym)

      # An option: its value, what it shows, its name and its button's own attributes.
      Segment = Struct.new(:value, :label, :icon, :aria_label, :html)

      private

      # The one tab stop: the selected option, else the first.
      def tab_stop?(segment) = selected ? segment.equal?(selected) : segment.equal?(segments.first)

      def value_string = value.to_s

      def value? = value.present?

      def orientation_name = orientation.to_s

      # Whether the group has an accessible name: label: or an aria label.
      def named?
        aria = html_attributes["aria"] || {}
        label.present? || html_attributes["aria-label"].present? || html_attributes["aria-labelledby"].present? ||
          aria["label"].present? || aria["labelledby"].present?
      end
    end
  end
end

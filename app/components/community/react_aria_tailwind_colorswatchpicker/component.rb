# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorswatchpicker
    # A radio group of rounded square colour swatches. The selected one wears
    # a two-line inner ring (foreground border, background outline inside it);
    # the arrow keys move between them. Each swatch is a native radio input
    # (visually hidden) inside a label, so selection, keyboard and form
    # submission need no JavaScript, and the ring shows the moment a swatch
    # is chosen.
    #
    # Adapted from React Aria's tailwind-colorswatchpicker (Apache-2.0,
    # Copyright Adobe), https://github.com/adobe/react-spectrum. Each swatch
    # is drawn by react-aria-tailwind-colorswatch; the focus ring of
    # tailwind-utils is inlined in the style.
    #
    # @example Choosing a brand colour
    #   <%= react_aria_tailwind_colorswatchpicker(colors: @palette, value: @color, name: "brand[color]", label: "Brand colour") %>
    class Component < Poetry::Core::Component
      helper :react_aria_tailwind_colorswatchpicker

      AGENT_RULES = [
        "colors: is a list of CSS colour strings, or { color:, label:, disabled: } hashes; label: names a swatch for screen readers.",
        "name: is the form field; value: is the selected colour, compared as written."
      ].freeze

      option :colors, ActiveModel::Type::Value.new, default: [].freeze, doc: "Swatches: CSS colour strings or { color:, label:, disabled: } hashes."
      option :value, :string, doc: "The selected colour, as it appears in colors."
      option :name, :string, default: "color", doc: "The form field name of the radio group."
      option :label, :string, doc: "The group's accessible name."
      option :layout, :string, default: "grid", doc: "grid wraps in a row; stack is one column."

      validates :layout, inclusion: { in: %w[grid stack] }

      part "react-aria-tailwind-colorswatchpicker", "The radio group",
           states: { "data-layout" => { condition: "always", values: %w[grid stack] } }
      part "react-aria-tailwind-colorswatchpicker-item", "One swatch: a label around a hidden radio",
           states: { "data-disabled" => { condition: "when the colour is disabled", values: %w[true] } }
      part "react-aria-tailwind-colorswatchpicker-ring", "The selected inner ring, shown while the radio is checked"

      private

      def swatches
        Array(colors).map do |entry|
          h = entry.is_a?(Hash) ? entry.symbolize_keys : { color: entry.to_s }
          h.merge(selected: value.present? && h[:color].to_s == value.to_s)
        end
      end
    end
  end
end

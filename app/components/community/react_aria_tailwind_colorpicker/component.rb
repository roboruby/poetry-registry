# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorpicker
    # The Tailwind colour picker: an unboxed button showing a rounded swatch
    # of the colour and a label, which opens a popover holding a saturation
    # and brightness area, a hue slider and a hex field, all editing the one
    # colour. The server renders every part at the value; in the browser the
    # css picker's controller keeps the area, the slider, the field and the
    # trigger's swatch in step and dispatches change with the colour as
    # #RRGGBB. A block replaces the default controls.
    #
    # Adapted from React Aria's tailwind-colorpicker (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. It subclasses the
    # merged react-aria-css-colorpicker port (its options, colour maths and
    # Stimulus controller) and composes the Tailwind swatch, area, slider and
    # field inside poetry_popover restyled by react-aria-tailwind-popover;
    # only the look differs.
    #
    # @example A fill colour
    #   <%= react_aria_tailwind_colorpicker(label: "Fill color", value: "#7f007f") %>
    class Component < Community::ReactAriaCssColorpicker::Component
      helper :react_aria_tailwind_colorpicker

      AGENT_RULES = [
        "value: is the colour as #rgb or #rrggbb; label: is the text beside the swatch.",
        "It runs the community--react-aria-css-colorpicker controller: listen for community--react-aria-css-colorpicker:change; detail.value is the colour as #RRGGBB."
      ].freeze

      part "react-aria-tailwind-colorpicker", "The picker: the trigger button and its popover"
      part "react-aria-tailwind-colorpicker-button", "The trigger: the swatch and the label"
      part "react-aria-tailwind-colorpicker-dialog", "The popover's controls column"

      private

      def dialog_label = label.presence || t("community.react_aria_tailwind_colorpicker.label", default: "Color picker")

      def popover
        Poetry::Ui::Popover::Component.new(align: :start, open:, label: dialog_label,
                                           content_class: "react-aria-tailwind-popover #{css(:popover)}")
      end

      # No label: the swatch names the colour in words ("cyan blue"), as the
      # original's does, and the trigger reads that name before its label.
      def swatch
        Community::ReactAriaTailwindColorswatch::Component.new(color: hex, id: swatch_id)
      end

      def panel_attributes = { class: css(:dialog), data: { slot: "react-aria-tailwind-colorpicker-dialog" }, **stimulus_attributes_for(:panel) }
    end
  end
end

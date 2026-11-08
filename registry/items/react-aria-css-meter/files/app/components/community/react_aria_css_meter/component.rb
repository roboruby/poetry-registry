# frozen_string_literal: true

module Community
  module ReactAriaCssMeter
    # A meter after React Aria's CSS Meter: Poetry's own poetry_meter
    # (role=meter, label, readout, track) laid out label and value over a
    # rounded inset track, with a fill whose colour follows how full it
    # is - success under 70 percent, warning under 90, destructive from 90
    # up. The level is worked out on the server from the range percentage
    # and lands on the root as data-level, so the stylesheet keys on one
    # attribute instead of on the bar's width.
    #
    # Adapted from React Aria's css-meter (Apache-2.0, Adobe),
    # https://github.com/adobe/react-spectrum. The original's green, orange
    # and red are the theme's success, warning and destructive tokens here.
    #
    # @example Storage nearly full
    #   <%= react_aria_css_meter(value: 92, label: "Storage space") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_meter

      AGENT_RULES = [
        "label: is required - it is the meter's accessible name and visible caption.",
        "The fill colour follows the range percentage (under 70 success, under 90 warning, " \
        "else destructive); never set it by hand."
      ].freeze

      option :value, :integer, required: true, doc: "The measured quantity, clamped into min:..max:."
      option :min, :integer, default: 0, doc: "The range's lower bound."
      option :max, :integer, default: 100, doc: "The range's upper bound - must exceed min:."
      option :label, :string, required: true, doc: "The meter's accessible name and visible caption."
      option :value_text, :string, doc: "Verbatim readout (\"46 of 50 GB\") replacing the percentage."
      option :show_value, :boolean, default: true, doc: "Set false to hide the visible readout."

      part "react-aria-css-meter", "The wrapper around poetry_meter, carrying data-level"

      # The root: the wrapper with the threshold level.
      def root_attributes
        super("data-level" => level)
      end

      # The meter itself, Poetry's own.
      def call
        element_tag(:div, **root_attributes) do
          render Poetry::Ui::Meter::Component.new(value: value, min: min, max: max, label: label,
                                                   value_text: value_text, show_value: show_value)
        end
      end

      # low under 70 percent of the range, medium under 90, high from 90 up.
      def level
        if percentage < 70 then "low"
        elsif percentage < 90 then "medium"
        else "high"
        end
      end

      def percentage
        return 0 unless max > min

        ((value.clamp(min, max) - min).to_f / (max - min) * 100)
      end

      private :percentage
    end
  end
end

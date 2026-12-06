# frozen_string_literal: true

module Community
  module ReactAriaTailwindMeter
    # A meter after React Aria's Tailwind Meter: Poetry's own poetry_meter
    # (role=meter, label, track) with the label and readout on one line
    # over a slim rounded track whose fill turns from success to warning to
    # destructive as it fills. From 80 percent the readout turns destructive
    # and gains a warning triangle. The level is worked out on the server
    # from the range percentage and rides the root as data-level, so the
    # stylesheet keys on one attribute.
    #
    # The readout with its icon is drawn over poetry_meter's own readout,
    # which stays in place (hidden) to hold the line's width; its text is
    # hidden from assistive tech, which reads the meter's name and
    # aria-valuenow, while the triangle is an image named Alert, as in the
    # original. The label row spans the meter's container; the track
    # stays 256px wide.
    #
    # Adapted from React Aria's tailwind-meter (Apache-2.0, Adobe),
    # https://github.com/adobe/react-spectrum. The original's green, orange
    # and red are the theme's success, warning and destructive tokens here.
    #
    # @example Storage nearly full
    #   <%= react_aria_tailwind_meter(value: 85, label: "Storage space") %>
    class Component < Poetry::Core::Component
      helper :react_aria_tailwind_meter

      AGENT_RULES = [
        "label: is required - it is the meter's accessible name and visible caption.",
        "The fill colour follows the range percentage (under 70 success, under 80 warning, " \
        "else destructive, with an alert icon in the readout); never set it by hand."
      ].freeze

      option :value, :integer, required: true, doc: "The measured quantity, clamped into min:..max:."
      option :min, :integer, default: 0, doc: "The range's lower bound."
      option :max, :integer, default: 100, doc: "The range's upper bound - must exceed min:."
      option :label, :string, required: true, doc: "The meter's accessible name and visible caption."
      option :value_text, :string, doc: "Verbatim readout (\"46 of 50 GB\") replacing the percentage."

      part "react-aria-tailwind-meter", "The wrapper around poetry_meter, carrying data-level"
      part "react-aria-tailwind-meter-value", "The visible readout, with the alert icon from 80 percent"

      # The root: the wrapper with the threshold level.
      def root_attributes
        super("data-level" => level)
      end

      # Poetry's meter, then the readout drawn over its own.
      def call
        element_tag(:div, **root_attributes) do
          safe_join([ meter, readout_part ])
        end
      end

      # low under 70 percent of the range, medium under 80, high from 80 up.
      def level
        if percentage < 70 then "low"
        elsif percentage < 80 then "medium"
        else "high"
        end
      end

      private

      def meter
        render Poetry::Ui::Meter::Component.new(value: value, min: min, max: max, label: label,
                                                 value_text: readout)
      end

      # The warning triangle is an image named Alert, as the original's; the
      # text beside it repeats poetry_meter's own readout and stays hidden.
      def readout_part
        content_tag(:span, "data-slot" => "react-aria-tailwind-meter-value", class: css(:readout)) do
          safe_join([ alert_icon, content_tag(:span, " #{readout}", "aria-hidden" => "true") ].compact)
        end
      end

      def alert_icon
        return unless level == "high"

        render Poetry::Ui::Icon::Component.new(name: :"triangle-alert", label: "Alert", class: css(:icon))
      end

      def readout
        value_text.presence || "#{percentage.round}%"
      end

      def percentage
        return 0 unless max > min

        (value.clamp(min, max) - min).to_f / (max - min) * 100
      end
    end
  end
end

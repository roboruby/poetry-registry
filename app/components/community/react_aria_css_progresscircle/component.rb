# frozen_string_literal: true

module Community
  module ReactAriaCssProgresscircle
    # A circular progress ring: a track circle and an arc over it, drawn
    # with a path length of 100 so the dash offset is the percentage. It is
    # a progressbar with aria-valuenow, min and max and an accessible
    # label; indeterminate drops aria-valuenow and shows a quarter arc that
    # spins once every 0.75 seconds.
    #
    # Adapted from React Aria's css-progresscircle (Apache-2.0, Adobe),
    # https://github.com/adobe/react-spectrum. The original spins the arc
    # with SMIL; a scoped CSS keyframe does it here and stops under reduced
    # motion. The strokes are theme tokens.
    #
    # @example A ring 40 percent full
    #   <%= react_aria_css_progresscircle(value: 40, label: "Upload") %>
    class Component < Poetry::Core::Component
      helper :react_aria_css_progresscircle

      AGENT_RULES = [
        "Always pass label: so the progressbar has an accessible name.",
        "indeterminate: true when the amount is unknown; value: is then ignored."
      ].freeze

      option :value, :float, default: 0, doc: "The current value, between 0 and max."
      option :max, :float, default: 100, doc: "The value at which the ring is full."
      option :label, :string, default: "Loading", doc: "The accessible name."
      option :size, :integer, default: 16, doc: "The diameter in pixels."
      option :indeterminate, :boolean, default: false, doc: "Shows a spinning quarter arc and omits aria-valuenow."

      part "react-aria-css-progresscircle", "The progressbar root, sized by size:"
      part "react-aria-css-progresscircle-svg", "The SVG that holds both circles"
      part "react-aria-css-progresscircle-track", "The full circle behind the arc"
      part "react-aria-css-progresscircle-arc", "The arc that shows the percentage"

      # The root: a progressbar sized to the diameter.
      def root_attributes
        attrs = { "role" => "progressbar", "aria-label" => label, "aria-valuemin" => 0,
                  "aria-valuemax" => num(max_value), "style" => "width: #{size.to_i}px; height: #{size.to_i}px" }
        attrs["aria-valuenow"] = num(clamped) unless indeterminate
        super(attrs)
      end

      # The arc's dash offset: 100 minus the filled percentage (25 when
      # indeterminate).
      def dash_offset
        num(100 - (indeterminate ? 25 : percentage))
      end

      def percentage
        return 0 if max_value <= 0
        (clamped / max_value * 100).round(2)
      end

      def num(number) = number.to_f == number.to_f.to_i ? number.to_i : number.to_f.round(2)

      def max_value = max.to_f

      def clamped = value.to_f.clamp(0, max_value)

      private :percentage, :max_value, :clamped, :num
    end
  end
end

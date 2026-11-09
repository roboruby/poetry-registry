# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorwheel
    # The Tailwind colour wheel: a full-spectrum conic ring (outer radius
    # 100, inner 74) over a checkerboard, with the ringed Tailwind thumb on
    # the ring's centre line at the hue's angle, filled with that hue. The
    # thumb holds a visually hidden range input, the slider assistive
    # technology and forms see. The server renders the thumb at the hue;
    # react-aria-css-colorwheel's controller drives the pointer and keys and
    # its stylesheet places the thumb and masks the ring.
    #
    # Adapted from React Aria's tailwind-colorwheel (Apache-2.0, Copyright
    # Adobe), https://github.com/adobe/react-spectrum. The thumb is
    # react-aria-tailwind-colorthumb.
    #
    # @example A wheel in a form
    #   <%= react_aria_tailwind_colorwheel(hue: 30, name: "theme[hue]") %>
    class Component < Poetry::Core::Component
      helper :react_aria_tailwind_colorwheel

      AGENT_RULES = [
        "hue: is degrees from 0 to 359, 0 red at three o'clock, increasing clockwise.",
        "Listen for community--react-aria-css-colorwheel:change (detail { hue, color }) or submit name: with a form; there is no callback option."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--react-aria-css-colorwheel" do
            register
            action :press, on: :pointerdown
            action :move, on: :pointermove
            action :release, on: :pointerup
            action :release, on: :pointercancel
          end
        end
        on :thumb do
          controller :"community--react-aria-css-colorwheel" do
            target :thumb
          end
        end
        on :input do
          controller :"community--react-aria-css-colorwheel" do
            target :input
            action :step, on: :keydown
            action :entered, on: :input
          end
        end
      end

      option :hue, :integer, default: 0, doc: "The hue in degrees, 0 to 359."
      option :name, :string, doc: "The form field name the hue submits under."
      option :label, :string, default: "Hue", doc: "The slider's accessible name."
      option :disabled, :boolean, default: false, doc: "Greys the wheel out and ignores input."

      part "react-aria-tailwind-colorwheel", "The wheel root"
      part "react-aria-tailwind-colorwheel-track", "The conic hue ring over the checkerboard"
      part "react-aria-tailwind-colorwheel-thumb", "Places the thumb on the ring at the hue"

      private

      def degrees = hue.to_i % 360

      def thumb_color = "hsl(#{degrees} 100% 50%)"

      def wheel_attributes
        attrs = { "style" => "--react-aria-css-colorwheel-hue: #{degrees}deg" }
        attrs["data-disabled"] = "true" if disabled
        root_attributes(attrs)
      end

      def input_attributes
        { type: "range", min: 0, max: 360, step: 1, value: degrees, name:, disabled:, class: "sr-only",
          aria: { label:, valuetext: "#{degrees}°" } }.merge(stimulus_attributes_for(:input))
      end
    end
  end
end

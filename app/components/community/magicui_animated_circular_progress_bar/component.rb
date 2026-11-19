# frozen_string_literal: true

module Community
  module MagicuiAnimatedCircularProgressBar
    # A circular gauge with its percentage in the middle: a filled arc
    # running clockwise from twelve o'clock for the value, a faint arc the
    # other way for the rest of the range, a small gap where they meet, and
    # the whole-number percentage centered inside. The server draws the
    # arcs at the value; re-rendered through a Turbo morph, they glide to
    # the new value with a CSS transition, and the number fades in on
    # load. Reduced motion keeps both still. The root is a progressbar
    # named by label:. A small controller redraws the arcs when the value
    # changes with no render: a host writing its value attribute, or a
    # button whose command names the gauge.
    #
    # Adapted from Magic UI's animated-circular-progress-bar (MIT,
    # Copyright (c) Magic UI), https://github.com/magicuidesign/magicui.
    # The original takes two raw colors; here the arcs wear the theme's
    # primary and a faint foreground, and indicator_class: and track_class:
    # take a stroke-* token to recolor them.
    #
    # @example A course's progress
    #   <%= magicui_animated_circular_progress_bar(value: @course.completed_lessons, max: @course.lessons, label: "Course progress") %>
    class Component < Poetry::Core::Component
      helper :magicui_animated_circular_progress_bar

      # The ring: radius 45 in a 100-unit box, its 10-unit stroke reaching
      # the box's edge.
      RADIUS = 45
      CIRCUMFERENCE = 2 * Math::PI * RADIUS
      # The share of the ring, in percent, left empty at each end of the fill.
      GAP = 5
      # The track shows while the value leaves it room, up to 90 percent.
      TRACK_LIMIT = 100 - (2 * GAP)
      # The fill starts at twelve o'clock and runs clockwise.
      INDICATOR_TRANSFORM = "rotate(-90 50 50)"
      # The track starts one gap before twelve o'clock and runs the other
      # way: turned 252 degrees, then mirrored top to bottom about the center.
      TRACK_TRANSFORM = "rotate(#{(270 - (GAP * 3.6)).round} 50 50) translate(0 100) scale(1 -1)"
      ARC = { "cx" => 50, "cy" => 50, "r" => RADIUS, "stroke-width" => 10, "stroke-linecap" => "round" }.freeze

      AGENT_RULES = [
        "value: is measured within min:..max: (0 to 100 by default) and shows as a whole percentage; the server draws the arcs.",
        "label: names the progressbar for screen readers. Recolor the arcs with a stroke-* token through indicator_class: and track_class:, never a raw color.",
        "Update the value through a Turbo morph to let the arcs glide; a replaced element shows the new value at once.",
        "On the client, a button with commandfor: the gauge's id and command: \"--increment\", \"--decrement\" or \"--cycle\" " \
        "moves it by the button's value; a host's own script writes the controller's value."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-animated-circular-progress-bar" do
            register
            value :value, from: :shown_value
            value :min
            value :max
            action :command, on: :command
          end
        end
        on(:track) { controller(:"community--magicui-animated-circular-progress-bar") { target :track } }
        on(:indicator) { controller(:"community--magicui-animated-circular-progress-bar") { target :indicator } }
        on(:value) { controller(:"community--magicui-animated-circular-progress-bar") { target :number } }
      end

      option :value, :float, required: true, doc: "The current value, within min:..max:."
      option :min, :float, default: 0, doc: "The range's lower bound."
      option :max, :float, default: 100, doc: "The range's upper bound; must exceed min:."
      option :label, :string, default: "Progress", doc: "The progressbar's accessible name."
      option :indicator_class, :string, doc: "Classes merged onto the filled arc, such as a stroke-* token (caller classes win)."
      option :track_class, :string, doc: "Classes merged onto the faint arc for the rest of the range (caller classes win)."

      part "magicui-animated-circular-progress-bar", "The progressbar root, a square the gauge fills"
      part "magicui-animated-circular-progress-bar-track", "The faint arc for the rest of the range; shown while the value is 90 percent or less"
      part "magicui-animated-circular-progress-bar-indicator", "The filled arc for the value, clockwise from twelve o'clock"
      part "magicui-animated-circular-progress-bar-value", "The whole-number percentage in the middle",
           states: { "data-current-value" => { condition: "always - the percentage shown" } }

      # Holds the range in order.
      # @api private
      def before_render
        raise ArgumentError, "#{self.class.name} max: must exceed min:" unless max > min
      end

      # The root: a progressbar carrying the value and its name.
      def root_attributes
        super(
          "role" => "progressbar", "aria-label" => label, "aria-valuemin" => number(min),
          "aria-valuemax" => number(max), "aria-valuenow" => shown_value
        )
      end

      private

      # The value held inside the range.
      def shown_value = number(value.clamp(min, max))

      # The value as a whole percentage of the range.
      def percent = (((value - min) / (max - min)) * 100).round.clamp(0, 100)

      def track? = percent <= TRACK_LIMIT

      def track_attributes
        hidden = "hidden" unless track?
        element_attributes(:track, ARC.merge("stroke-dasharray" => dasharray([ TRACK_LIMIT - percent, 0 ].max),
                                             "transform" => TRACK_TRANSFORM,
                                             "class" => css(:track, class: class_names(track_class, hidden))))
      end

      def indicator_attributes
        element_attributes(:indicator, ARC.merge("stroke-dasharray" => dasharray(percent),
                                                 "transform" => INDICATOR_TRANSFORM, "class" => css(:indicator, class: indicator_class)))
      end

      def value_attributes = element_attributes(:value, { "data-current-value" => percent })

      # A dash as long as share percent of the ring, then a gap of the rest.
      def dasharray(share) = "#{(share * CIRCUMFERENCE / 100).round(3)} #{CIRCUMFERENCE.round(3)}"

      def number(given) = given == given.to_i ? given.to_i : given
    end
  end
end

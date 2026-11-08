# frozen_string_literal: true

module Community
  module MagicuiAnimatedBeam
    # A beam of light that runs along a faint curved line between two
    # elements, the way an integrations diagram shows data flowing into a
    # hub. It is an aria-hidden svg laid over its positioned container; the
    # elements it joins are named by id and sit in the same container. Only
    # the browser knows where they land, so a small Stimulus controller
    # draws the curve between their centers and again whenever the box or
    # either end changes size. The light is a gradient band that crosses
    # the container on a CSS keyframe, seen only where the line runs; it
    # stops, out of sight, under reduced motion, and the faint line stays.
    #
    # Adapted from Magic UI's animated-beam (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original animates the
    # gradient's own coordinates with motion; here a rect filled with the
    # same gradient travels behind a mask cut from the line, which paints
    # the same pixels with a keyframe.
    #
    # @example Two nodes and a beam between them
    #   <div class="relative flex items-center justify-between p-10">
    #     <div id="beam-user" class="z-10 size-12 rounded-full border-2 bg-background p-3"><%= poetry_icon(name: :user) %></div>
    #     <div id="beam-hub" class="z-10 size-12 rounded-full border-2 bg-background p-3"><%= poetry_icon(name: :sparkles) %></div>
    #     <%= magicui_animated_beam(from: "beam-user", to: "beam-hub", curvature: -40) %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_animated_beam

      # The original's ease-out-expo curve, cubic-bezier(0.16, 1, 0.3, 1).
      EASE = [ 0.16, 1, 0.3, 1 ].freeze
      # Points on the curve when a repeat delay folds a pause into it.
      EASE_SAMPLES = 32
      # Any CSS color or var(), and nothing that leaves the declaration.
      CSS_COLOR = /\A[^;{}<>"'\\]+\z/

      AGENT_RULES = [
        "Place it inside the relative container that holds both ends; from: and to: are their ids, and the ends take z-10 to sit over the line.",
        "One beam per connection: reverse: runs the light right to left, curvature: bends the line, the offsets move its ends off center."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-animated-beam" do
            register
            value :from
            value :to
            value :curvature
            value :start_x_offset
            value :start_y_offset
            value :end_x_offset
            value :end_y_offset
          end
        end
        on :path do
          controller :"community--magicui-animated-beam" do
            target :path
          end
        end
        on :trace do
          controller :"community--magicui-animated-beam" do
            target :path
          end
        end
      end

      option :from, :string, required: true, doc: "The id of the element the beam starts at, inside the same container."
      option :to, :string, required: true, doc: "The id of the element the beam ends at, inside the same container."
      option :curvature, :float, default: 0, doc: "Bends the line: its control point sits this many pixels above the start, below when negative."
      option :reverse, :boolean, default: false, doc: "Runs the light from right to left across the container."
      option :duration, :float, default: 5, doc: "Seconds the light takes to cross the container."
      option :delay, :float, default: 0, doc: "Seconds before the first crossing."
      option :repeat, :integer, doc: "Crossings after the first; nil repeats forever."
      option :repeat_delay, :float, default: 0, doc: "Seconds between crossings."
      option :path_color, :string, doc: "The faint line's color, any CSS color; the muted foreground token when nil."
      option :path_width, :float, default: 2, doc: "The line's width, in pixels."
      option :path_opacity, :float, default: 0.2, doc: "The faint line's opacity, from 0 to 1."
      option :gradient_start_color, :string, default: "var(--chart-1)", doc: "The light's head color, any CSS color."
      option :gradient_stop_color, :string, default: "var(--chart-4)", doc: "The light's tail color, any CSS color."
      option :start_x_offset, :float, default: 0, doc: "Moves the start right of its element's center, in pixels."
      option :start_y_offset, :float, default: 0, doc: "Moves the start below its element's center, in pixels."
      option :end_x_offset, :float, default: 0, doc: "Moves the end right of its element's center, in pixels."
      option :end_y_offset, :float, default: 0, doc: "Moves the end below its element's center, in pixels."

      validates :duration, :path_width, numericality: { greater_than: 0 }
      validates :delay, :repeat_delay, numericality: { greater_than_or_equal_to: 0 }
      validates :repeat, numericality: { only_integer: true, greater_than_or_equal_to: 0, allow_nil: true }
      validates :path_opacity, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
      validates :path_color, :gradient_start_color, :gradient_stop_color, format: { with: CSS_COLOR, allow_nil: true }

      part "magicui-animated-beam", "The aria-hidden svg covering its positioned container"
      part "magicui-animated-beam-path", "The faint line between the two ends, drawn by the controller"
      part "magicui-animated-beam-light", "The gradient band that crosses the container, seen through the line",
           vars: { "--magicui-animated-beam-duration" => "one crossing, with the repeat delay",
                   "--magicui-animated-beam-delay" => "the wait before the first crossing",
                   "--magicui-animated-beam-repeat" => "how many crossings, or infinite",
                   "--magicui-animated-beam-ease" => "the crossing's easing" }
      part "magicui-animated-beam-trace", "The line again, inside the mask the light shows through"

      # The root: decoration, hidden from assistive technology.
      def root_attributes
        super("aria-hidden" => "true", "fill" => "none")
      end

      private

      def gradient_id
        @gradient_id ||= "#{poetry_instance_id("magicui-animated-beam")}-gradient"
      end

      def mask_id = gradient_id.sub(/-gradient\z/, "-mask")

      def path_attributes
        element_attributes(:path, { "d" => "", "stroke-width" => number(path_width), "stroke-opacity" => number(path_opacity),
                                    "stroke-linecap" => "round", "style" => path_color && "stroke: #{path_color}" }.compact)
      end

      def trace_attributes
        element_attributes(:trace, { "d" => "", "stroke" => "white", "stroke-width" => number(path_width), "stroke-linecap" => "round" })
      end

      # The band is a tenth of the container wide and starts just past the
      # edge it enters from, out of sight until the keyframe moves it.
      def light_attributes
        element_attributes(:light, { "x" => reverse ? "100%" : "-10%", "y" => "0", "width" => "10%", "height" => "100%",
                                     "fill" => "url(##{gradient_id})", "stroke" => "none", "data-reverse" => reverse || nil,
                                     "style" => light_style }.compact)
      end

      def light_style
        "--magicui-animated-beam-duration: #{number(duration + repeat_delay)}s; " \
          "--magicui-animated-beam-delay: #{number(delay)}s; " \
          "--magicui-animated-beam-repeat: #{repeat.nil? ? "infinite" : repeat + 1}; " \
          "--magicui-animated-beam-ease: #{easing}"
      end

      # The head leads: on the right going right, on the left in reverse.
      def gradient_attributes
        { "id" => gradient_id, "x1" => reverse ? "0%" : "100%", "x2" => reverse ? "100%" : "0%", "y1" => "0%", "y2" => "0%" }
      end

      # The original's curve; with a repeat delay, the same curve squeezed
      # into the crossing's share of the cycle and held for the pause.
      def easing
        return "cubic-bezier(#{EASE.join(", ")})" unless repeat_delay.positive?

        share = duration / (duration + repeat_delay) * 100
        points = (0..EASE_SAMPLES).map do |step|
          t = step.fdiv(EASE_SAMPLES)
          "#{number(bezier(t, EASE[1], EASE[3]))} #{number(bezier(t, EASE[0], EASE[2]) * share)}%"
        end
        "linear(#{points.join(", ")}, 1 100%)"
      end

      def bezier(t, first, second) = (3 * ((1 - t)**2) * t * first) + (3 * (1 - t) * (t**2) * second) + (t**3)

      def number(value) = format("%g", value.to_f.round(4))
    end
  end
end

# frozen_string_literal: true

module Community
  module CultUiSquiggleArrow
    # A hand-drawn squiggly arrow as an SVG: three line styles (wavy, bouncy,
    # smooth), four directions and a size. The body and head are two stroked
    # paths in a 220 by 120 viewBox, drawn in currentColor (text-foreground
    # unless a text colour class says otherwise); the direction turns them
    # about the viewBox's middle with a transform on the group, so a turned
    # arrow draws whole. Width, height and stroke width are SVG attributes.
    #
    # Adapted from cult-ui's squiggle-arrow (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The default wavy arrow
    #   <%= cult_ui_squiggle_arrow %>
    #
    # @example A bouncy arrow pointing down, in a colour
    #   <%= cult_ui_squiggle_arrow(variant: :bouncy, direction: :down, class: "text-primary") %>
    #
    # @example A larger, heavier arrow
    #   <%= cult_ui_squiggle_arrow(width: 300, height: 150, stroke_width: 4) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_squiggle_arrow

      # The original's paths, per variant: the squiggly body and the head.
      PATHS = {
        wavy: {
          body: "M 15 50 Q 35 35, 55 48 T 95 52 Q 115 48, 135 50 Q 145 52, 155 48",
          head: "M 155 48 Q 147 44, 143 42 M 155 48 Q 148 53, 144 56"
        },
        bouncy: {
          body: "M 15 50 Q 45 32, 65 50 Q 85 68, 105 50 Q 125 32, 145 50 Q 152 54, 158 50",
          head: "M 158 50 Q 149 45, 145 43 M 158 50 Q 150 56, 146 59"
        },
        smooth: {
          body: "M 15 50 Q 60 38, 100 48 Q 135 56, 158 50",
          head: "M 158 50 Q 149 45, 145 43 M 158 50 Q 150 56, 146 59"
        }
      }.freeze

      # The original's turn of the group, per direction.
      ROTATIONS = {
        right: "rotate(0)",
        left: "rotate(180 100 50)",
        down: "rotate(90 100 50)",
        up: "rotate(-90 100 50)"
      }.freeze

      AGENT_RULES = [
        "variant: is :wavy, :bouncy or :smooth; direction: is :right, :left, :down or :up.",
        "width:, height: and stroke_width: are numbers written as SVG attributes (200, 100 and 2.5 by default); " \
        "the SVG is max-w-full so it shrinks inside a narrow container.",
        "The arrow draws in currentColor: pass a text colour class (class: \"text-primary\") to recolour it."
      ].freeze

      style :variant, default: :wavy, variants: PATHS.keys, doc: "The line's style: wavy, bouncy or smooth."
      style :direction, default: :right, variants: ROTATIONS.keys, doc: "Which way the arrow points."

      option :width, :float, default: 200, doc: "The SVG's width attribute, in pixels."
      option :height, :float, default: 100, doc: "The SVG's height attribute, in pixels."
      option :stroke_width, :float, default: 2.5, doc: "The stroke width, in viewBox units."
      option :label, :string, default: "Squiggly arrow", doc: "The title that names the arrow for assistive technology."

      part "cult-ui-squiggle-arrow", "The SVG"

      private

      def title_id = @title_id ||= "#{poetry_instance_id("cult-ui-squiggle-arrow")}-title"

      def paths = PATHS.fetch(variant.to_sym)

      def rotation = ROTATIONS.fetch(direction.to_sym)

      def number(value) = (value.to_f % 1).zero? ? value.to_i : value

      def svg_attributes
        root_attributes(
          width: number(width), height: number(height), viewBox: "-10 -10 220 120", fill: "none",
          xmlns: "http://www.w3.org/2000/svg", role: "img", "aria-labelledby": title_id
        )
      end

      def stroke_attributes = { stroke: "currentColor", "stroke-width": number(stroke_width), "stroke-linecap": "round" }
    end
  end
end

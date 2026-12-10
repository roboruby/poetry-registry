# frozen_string_literal: true

module Community
  module AstryxComponentSpinner
    # A busy indicator: a track ring with an arc, three eighths of the ring,
    # turning once every 730ms. Four sizes and four shades. It is one
    # progressbar with no value, named "Loading" unless label: gives it
    # visible text, which then names it and sits under the ring.
    #
    # Adapted from Astryx's Spinner (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Spinner/Spinner.tsx
    # and spinnerRotor.ts at v0.7.22.
    #
    # @example A large spinner, and one with a label
    #   <%= astryx_component_spinner(size: :lg) %>
    #   <%= astryx_component_spinner(size: :lg, label: "Loading results") %>
    class Component < Poetry::Core::Component
      helper :astryx_component_spinner

      # Diameter and stroke width in px, per size: the box is the diameter
      # plus a stroke width on each side.
      SIZES = { sm: [ 10, 2 ], md: [ 14, 3 ], lg: [ 18, 3 ], xl: [ 28, 4 ] }.freeze
      SHADES = %i[default subtle on_media inherit].freeze
      # The fraction of the ring the arc covers.
      ARC_FRACTION = 0.375

      AGENT_RULES = [
        "It is for a wait of unknown length (a fetch, a submit); content of known shape is a skeleton instead.",
        "Pick shade: :inherit inside coloured text (a button), :on_media over an image or a dark fill; the default follows the theme's primary.",
        "label: puts visible text under the ring and names the progressbar; without it the name is \"Loading\".",
        "It never shrinks in a flex row, and it keeps turning under reduced motion, at a slower pace."
      ].freeze

      option :size, :symbol, default: :md, doc: "sm, md, lg or xl: a ring of 10, 14, 18 or 28 px."
      option :shade, :symbol, default: :default, doc: "default (the theme's primary), subtle (muted text), on_media (white, for images and dark fills) or inherit (the surrounding text colour)."
      option :label, :string, doc: "Visible text under the spinner, which also names the progressbar. Blank shows none."

      validates :size, inclusion: { in: SIZES.keys }
      validates :shade, inclusion: { in: SHADES }

      part "astryx-component-spinner", "The root: the progressbar, or the column holding it and its label. Carries data-size and data-shade"
      part "astryx-component-spinner-ring", "The progressbar inside the column, when there is a label"
      part "astryx-component-spinner-track", "The SVG that draws the full track ring"
      part "astryx-component-spinner-rotor", "The span that turns, holding the arc"
      part "astryx-component-spinner-arc", "The arc circle"
      part "astryx-component-spinner-label", "The visible label"

      # The spinner: a bare progressbar, or a column with a label under it.
      # @api private
      def call
        return progressbar(root_attributes({})) unless label?

        element_tag(:span, safe_join([ progressbar({ "data-slot" => "astryx-component-spinner-ring" }), label_tag ]),
                    **root_attributes({}))
      end

      # The root's attributes: the size and shade the stylesheet reads, and,
      # without a label, the progressbar's role and name.
      # @api private
      def root_attributes(attrs = {})
        attrs = attrs.merge("data-size" => size.to_s, "data-shade" => shade.to_s.dasherize)
        attrs = attrs.merge(bar_attributes) unless label?
        super(attrs)
      end

      private

      def label? = label.present?

      def diameter = SIZES.fetch(size).first

      def stroke = SIZES.fetch(size).last

      def frame = diameter + (stroke * 2)

      def circumference = Math::PI * diameter

      def label_id = @label_id ||= poetry_instance_id("astryx-component-spinner-label")

      def bar_attributes
        name = label? ? { "aria-labelledby" => label_id } : { "aria-label" => "Loading" }
        { "role" => "progressbar" }.merge(name)
      end

      def progressbar(attrs)
        attrs = attrs.merge(bar_attributes).merge("data-size" => size.to_s) if label?
        element_tag(:span, safe_join([ track, rotor ]), **attrs)
      end

      def track
        element_tag(:svg, element_tag(:circle, "", **circle_attributes("astryx-component-spinner-track")),
                    "data-slot" => "astryx-component-spinner-track", "aria-hidden" => "true",
                    "width" => frame, "height" => frame, "viewBox" => "0 0 #{frame} #{frame}")
      end

      def rotor
        arc = circumference * ARC_FRACTION
        circle = element_tag(:circle, "",
                             **circle_attributes("astryx-component-spinner-arc"),
                             "stroke-dasharray" => "#{arc.round(3)} #{(circumference - arc).round(3)}")
        svg = element_tag(:svg, circle, "width" => frame, "height" => frame, "viewBox" => "0 0 #{frame} #{frame}")
        element_tag(:span, svg, "data-slot" => "astryx-component-spinner-rotor", "aria-hidden" => "true")
      end

      def circle_attributes(slot)
        { "data-slot" => slot, "cx" => frame / 2.0, "cy" => frame / 2.0, "r" => diameter / 2.0,
          "stroke-width" => stroke }
      end

      def label_tag
        element_tag(:span, label, id: label_id, "data-slot" => "astryx-component-spinner-label",
                                  class: "astryx-component-text", "data-type" => "body", "data-color" => "primary",
                                  "data-weight" => "bold")
      end
    end
  end
end

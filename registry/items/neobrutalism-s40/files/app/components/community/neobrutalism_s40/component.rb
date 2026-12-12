# frozen_string_literal: true

module Community
  module NeobrutalismS40
    # Star 40 of Neobrutalism components' forty stars: one shape, drawn as a
    # single path on a 200 by 200 inline SVG. It fills with the text colour
    # unless color: names another, and takes an outline from stroke: and
    # stroke_width:. size: (or width: and height:) gives the svg its box;
    # with none of them the svg has no width or height and takes its box from
    # its classes. It is decoration, hidden from assistive technology, until
    # label: names it.
    #
    # Adapted from Neobrutalism components' s40 (MIT, Copyright (c) 2023
    # Samuel Breznjak), https://github.com/ekmas/neobrutalism-components.
    #
    # @example In the library's main colour with a 3px ink outline
    #   <%= neobrutalism_s40(size: 200, color: "var(--neobrutalism-main, hsl(217 100% 66%))",
    #                       stroke: "var(--neobrutalism-border, var(--foreground))", stroke_width: 3) %>
    # @example Sized and painted by its classes, and named
    #   <%= neobrutalism_s40(class: "size-12 text-primary", label: "Featured") %>
    class Component < Poetry::Core::Component
      helper :neobrutalism_s40

      AGENT_RULES = [
        "color: and stroke: are written into the path's fill and stroke attributes, so any CSS colour or var() works; " \
        "leave color: unset to paint the star in the text colour (a text-* class).",
        "size: sets width and height in px and wins over width: and height:; with none of the three, size the svg " \
        "with classes (size-12, or w-full h-full inside a sized box).",
        "It is hidden from assistive technology; pass label: when the star says something on its own."
      ].freeze

      option :color, :string, default: "currentColor", doc: "The shape's fill: any CSS colour or var()."
      option :size, ActiveModel::Type::Value.new, doc: "The svg's width and height in px; wins over width: and height:."
      option :width, ActiveModel::Type::Value.new, doc: "The svg's width attribute when size: is not given."
      option :height, ActiveModel::Type::Value.new, doc: "The svg's height attribute when size: is not given."
      option :stroke, :string, doc: "The outline's colour: any CSS colour or var(). No outline when unset."
      option :stroke_width, ActiveModel::Type::Value.new,
             doc: "The outline's width in viewBox units: 2 is 2px when the star is 200px."
      option :path_class, :string, doc: "Classes on the path (stroke-3, stroke-foreground, ...)."
      option :label, :string, doc: "The accessible name. Given, the star is an image with this name; else it is hidden."

      part "neobrutalism-s40", "The svg, which takes class: and any other html attribute"
      part "neobrutalism-s40-path", "The shape, which takes color:, stroke:, stroke_width: and path_class:"

      private

      def root_attributes
        super({ "viewBox" => "0 0 200 200", "fill" => "none", "width" => size || width, "height" => size || height,
                **accessibility })
      end

      # Hidden by default; an image named by label: when given.
      def accessibility
        return { "aria-hidden" => "true", "focusable" => "false" } if label.blank?

        { "role" => "img", "aria-label" => label }
      end

      # The path's own attributes; its d is written in the template.
      def path_attributes
        { "data-slot" => "#{root_slot}-path", "class" => path_class.presence, "fill" => color.presence || "currentColor",
          "stroke" => stroke.presence, "stroke-width" => stroke_width }.compact
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module AstryxComponentHeading
    # A heading: the h1 to h6 element for a level, with the level's size and
    # weight from the theme's type scale. It is the astryx-component-text
    # component with a heading's element, so its colour roles, weight,
    # alignment, wrapping, Capsize trim, strikethrough and line clamp (with
    # the full-text tooltip while the box cuts the text) all carry over.
    # level: picks the element and the scale (a missing or invalid level is
    # level 2), accessibility_level: writes an aria-level when the outline
    # differs from the look, and type: display_1, display_2 or display_3
    # takes the display scale (larger, lighter) while the element stays the
    # level's. Headings are blocks by default.
    #
    # Adapted from Astryx's Heading (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Heading/Heading.tsx
    # and Text/text.stylex.ts (sizeByLevelStyles) at v0.7.22. It subclasses
    # the astryx-component-text component rather than copying it.
    #
    # @example A page title with the outline's second level, and a clamped card title
    #   <%= astryx_component_heading(level: 1) { "Dashboard Overview" } %>
    #   <%= astryx_component_heading(level: 3, accessibility_level: 2, max_lines: 1) { @card.title } %>
    class Component < Community::AstryxComponentText::Component
      helper :astryx_component_heading

      # The visual types a heading takes: its level's own, or a display size.
      HEADING_TYPES = %i[body display_1 display_2 display_3].freeze

      AGENT_RULES = [
        "level: 1-6 picks the h1-h6 element and the type scale; pass it on every heading (without a valid level it is an h2).",
        "accessibility_level: writes aria-level only when it differs from level; use it when the outline differs from the look.",
        "type: display_1, display_2 or display_3 takes the display scale and keeps the element by level; weight: wins over a level's or a type's weight.",
        "max_lines: clamps with an ellipsis and shows the full text in a tooltip only while it is cut; give a clamped heading in a flex row min-w-0."
      ].freeze

      option :level, :integer, default: 2, doc: "The heading level, 1 to 6: the element (h1-h6) and the size and weight from the scale; anything else renders level 2."
      option :accessibility_level, :integer, doc: "The outline level, 1 to 6, written as aria-level when it differs from level."
      option :type, :symbol, default: :body, doc: "body (the level's own size and weight) or a display size: display_1, display_2, display_3."
      option :display, :symbol, default: :block, doc: "block (the default) or inline; block whenever max_lines or capsize is set."

      # The text's checks again, without its as: (a heading's element comes
      # from its level) and with the heading's types.
      clear_validators!
      validates :type, inclusion: { in: HEADING_TYPES }
      validates :size, inclusion: { in: SIZES }, allow_nil: true
      validates :color, inclusion: { in: COLORS }, allow_nil: true
      validates :weight, inclusion: { in: WEIGHTS }, allow_nil: true
      validates :display, inclusion: { in: DISPLAYS }
      validates :max_lines, inclusion: { in: 0..MAX_LINES }
      validates :word_break, inclusion: { in: WORD_BREAKS }, allow_nil: true
      validates :text_wrap, inclusion: { in: TEXT_WRAPS }, allow_nil: true
      validates :justify, inclusion: { in: JUSTIFIES }
      validates :truncate_tooltip, inclusion: { in: [ true, false, *TOOLTIP_SIDES.keys ] }
      validates :accessibility_level, inclusion: { in: 1..6 }, allow_nil: true

      part "astryx-component-heading", "The heading element. Clamped with its tooltip on, it is the tooltip's trigger: " \
                                       "its slot is tooltip-trigger, its id the tooltip's, and it sits in the tooltip's " \
                                       "display: contents wrapper",
           states: {
             "data-level" => { condition: "always - the level the element and scale come from", values: %w[1 2 3 4 5 6] },
             "data-type" => { condition: "set for a display type", values: %w[display-1 display-2 display-3] }
           }

      # The heading's element: h1 to h6 by level.
      def as = :"h#{resolved_level}"

      # The text's attributes with the heading's: the level (a scale for
      # the stylesheet), a display type only when one was asked for, and
      # an aria-level only when it differs from the level.
      def root_attributes
        result = super
        result.delete("data-type") unless type.to_s.start_with?("display")
        result["data-level"] = resolved_level.to_s
        result["aria-level"] = accessibility_level.to_s if accessibility_level && accessibility_level != resolved_level
        result
      end

      private

      # level as 1 to 6, or 2 when it is anything else.
      def resolved_level = (1..6).cover?(level) ? level : 2
    end
  end
end

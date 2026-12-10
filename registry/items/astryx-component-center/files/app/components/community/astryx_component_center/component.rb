# frozen_string_literal: true

module Community
  module AstryxComponentCenter
    # A flex box that centres its content: on both axes (the default), on the
    # flex main axis only (:horizontal, justify-content) or on the cross axis
    # only (:vertical, align-items). inline: true makes it inline-flex, to sit
    # in a line of text. Padding takes a step of the spacing scale (0, 0.5, 1,
    # 1.5, 2, 3, 4, 5, 6, 8, 10) and resolves per edge, the most specific
    # given winning: the edge, then its axis, then padding. No JavaScript.
    #
    # Adapted from Astryx's Center (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Center/Center.tsx
    # at v0.7.22, its padding from packages/core/src/Layout/padding.stylex.ts.
    # The original's width, height, maxWidth and minHeight take runtime values
    # into an inline style; here they are the host's classes (w-full,
    # max-w-md, h-60, min-h-64).
    #
    # @example A fixed-height box with its content in the middle
    #   <%= astryx_component_center(class: "w-full h-60") do %>
    #     <p>Nothing here yet</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_center

      AXES = %i[both horizontal vertical].freeze
      # The spacing scale's steps, for every padding.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      # A tag name: letters, digits and dashes, starting with a letter.
      TAG_NAME = /\A[a-z][a-z0-9-]*\z/i

      AGENT_RULES = [
        "axis: is :both (the default), :horizontal or :vertical; the single-axis names follow the flex main and cross axes.",
        "Size the box with classes (w-full, h-60, max-w-md, min-h-64): it takes no width or height option.",
        "Padding takes a step of the scale: 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10."
      ].freeze

      style :axis, default: :both, variants: AXES,
                   doc: "both centres on the two axes; horizontal centres along the main axis, vertical along the cross axis."

      option :inline, :boolean, default: false, doc: "Renders inline-flex, for centring inside a line of text."
      option :padding, :float, doc: "Padding on every edge: a step of the spacing scale."
      option :padding_inline, :float, doc: "Padding on both inline edges, over padding."
      option :padding_inline_start, :float, doc: "Padding on the inline start edge (left in a left-to-right page), over padding_inline and padding."
      option :padding_inline_end, :float, doc: "Padding on the inline end edge, over padding_inline and padding."
      option :padding_block, :float, doc: "Padding on the top and bottom edges, over padding."
      option :padding_block_start, :float, doc: "Padding on the top edge, over padding_block and padding."
      option :padding_block_end, :float, doc: "Padding on the bottom edge, over padding_block and padding."
      option :as, :symbol, default: :div, doc: "The element it renders as: section, span, ..."

      validates :axis, inclusion: { in: AXES }
      validates :padding, :padding_inline, :padding_inline_start, :padding_inline_end,
                :padding_block, :padding_block_start, :padding_block_end, inclusion: { in: STEPS }, allow_nil: true

      part "astryx-component-center", "The flex box: its content is centred in it",
           states: {
             "data-axis" => { condition: "always - the axis", values: AXES.map(&:to_s) }
           }

      # Refuses a tag name that is not one.
      # @api private
      def before_render
        return if as.to_s.match?(TAG_NAME)

        raise ArgumentError, "astryx_component_center as: #{as.inspect} is not a tag name"
      end

      # The element, holding the content.
      # @api private
      def call
        element_tag(as, content || "", **root_attributes)
      end

      # The root's attributes: the axis, as the original reflects it.
      def root_attributes
        super({ "data-axis" => axis.to_s })
      end

      # The root's classes: the display, the dictionary's axis, then the
      # padding picked by value. The caller's classes come after these and win.
      def css(element = nil, **options)
        element ? super : classnames(inline ? "inline-flex" : "flex", super, *padding_classes)
      end

      private

      def padding_classes
        [
          Style::PADDING_INLINE_START[step(padding_inline_start || padding_inline || padding)],
          Style::PADDING_INLINE_END[step(padding_inline_end || padding_inline || padding)],
          Style::PADDING_BLOCK_START[step(padding_block_start || padding_block || padding)],
          Style::PADDING_BLOCK_END[step(padding_block_end || padding_block || padding)]
        ].compact
      end

      # The scale's own step for a value (2 for 2.0), nil off the scale.
      def step(value) = STEPS.find { _1 == value }
    end
  end
end

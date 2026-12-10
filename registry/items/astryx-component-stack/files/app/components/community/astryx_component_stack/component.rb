# frozen_string_literal: true

module Community
  module AstryxComponentStack
    # A flex container that lays its children out in a column (the default)
    # or a row, with a gap and padding from the spacing scale (0, 0.5, 1,
    # 1.5, 2, 3, 4, 5, 6, 8, 10), wrapping, and scrolling. Alignment is
    # named by the screen's axes, h_align and v_align, or by the flex axes,
    # justify (the main axis) and align (the cross axis), and lands on
    # justify-content or align-items by direction: in a row h_align is the
    # main axis, in a column v_align is. h_align and v_align win over the
    # alias for their axis. A value an axis has no rule for (stretch on the
    # main axis, between on the cross) sets nothing. Padding resolves per
    # edge, the most specific given winning: the edge, then its axis, then
    # padding. No JavaScript.
    #
    # Adapted from Astryx's Stack (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/Stack/Stack.tsx
    # and stack.stylex.ts at v0.7.22, its padding from
    # packages/core/src/Layout/padding.stylex.ts. The original's width,
    # height, maxWidth and minHeight take runtime values into an inline
    # style; here they are the host's classes (w-full, max-w-md, min-h-64).
    #
    # @example A row of actions, centred on the cross axis
    #   <%= astryx_component_stack(direction: :horizontal, gap: 2, v_align: :center) do %>
    #     <%= poetry_button(variant: :secondary) { "Cancel" } %>
    #     <%= poetry_button { "Save" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_stack

      DIRECTIONS = %i[vertical horizontal].freeze
      WRAPS = %i[nowrap wrap wrap_reverse].freeze
      # The spacing scale's steps, for gap and every padding.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      # Main-axis values, cross-axis values, and either for h_align and v_align.
      MAIN = Style::JUSTIFY.keys.freeze
      CROSS = Style::ITEMS.keys.freeze
      ALIGNMENTS = (MAIN | CROSS).freeze
      # A tag name: letters, digits and dashes, starting with a letter.
      TAG_NAME = /\A[a-z][a-z0-9-]*\z/i

      AGENT_RULES = [
        "Space children with gap:, never margins on the children; gap and every padding take a step of the scale: 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10.",
        "direction: is :vertical (the default) or :horizontal. h_align and v_align follow the screen; justify (main axis) and align (cross axis) follow the direction.",
        "Size the stack with classes (w-full, max-w-md, min-h-64): it takes no width or height option.",
        "A scrollable: stack whose content holds nothing focusable takes tabindex: 0, role: \"region\" and an aria label, so the keyboard reaches it."
      ].freeze

      style :direction, default: :vertical, variants: DIRECTIONS,
                        doc: "vertical stacks top to bottom; horizontal runs along the inline axis, right to left in a right-to-left page."
      style :wrap, variants: WRAPS, doc: "Whether children wrap onto more lines; unset is the browser's nowrap."

      option :gap, :float, doc: "The space between children: a step of the spacing scale."
      option :h_align, :symbol, doc: "Horizontal alignment: justify-content in a row (start, center, end, between, around, evenly), align-items in a column (start, center, end, stretch)."
      option :v_align, :symbol, doc: "Vertical alignment: align-items in a row (start, center, end, stretch), justify-content in a column (start, center, end, between, around, evenly)."
      option :justify, :symbol, doc: "Main-axis alignment, justify-content, whichever the direction; h_align or v_align on that axis wins."
      option :align, :symbol, doc: "Cross-axis alignment, align-items, whichever the direction; h_align or v_align on that axis wins."
      option :padding, :float, doc: "Padding on every edge: a step of the spacing scale."
      option :padding_inline, :float, doc: "Padding on both inline edges, over padding."
      option :padding_inline_start, :float, doc: "Padding on the inline start edge (left in a left-to-right page), over padding_inline and padding."
      option :padding_inline_end, :float, doc: "Padding on the inline end edge, over padding_inline and padding."
      option :padding_block, :float, doc: "Padding on the top and bottom edges, over padding."
      option :padding_block_start, :float, doc: "Padding on the top edge, over padding_block and padding."
      option :padding_block_end, :float, doc: "Padding on the bottom edge, over padding_block and padding."
      option :scrollable, :boolean, default: false, doc: "Scrolls what overflows (overflow: auto)."
      option :as, :symbol, default: :div, doc: "The element it renders as: section, ul, nav, ..."

      validates :gap, :padding, :padding_inline, :padding_inline_start, :padding_inline_end,
                :padding_block, :padding_block_start, :padding_block_end, inclusion: { in: STEPS }, allow_nil: true
      validates :h_align, :v_align, inclusion: { in: ALIGNMENTS }, allow_nil: true
      validates :justify, inclusion: { in: MAIN }, allow_nil: true
      validates :align, inclusion: { in: CROSS }, allow_nil: true

      part "astryx-component-stack", "The flex container: its children are the stack's items",
           states: {
             "data-direction" => { condition: "always - the direction", values: DIRECTIONS.map(&:to_s) },
             "data-gap" => "set when gap: is: the step, as written on the scale (0.5, 2)",
             "data-wrap" => { condition: "set when wrap: is", values: %w[nowrap wrap wrap-reverse] }
           }

      # Refuses a tag name that is not one.
      # @api private
      def before_render
        return if as.to_s.match?(TAG_NAME)

        raise ArgumentError, "astryx_component_stack as: #{as.inspect} is not a tag name"
      end

      # The element, holding the children.
      # @api private
      def call
        element_tag(as, content || "", **root_attributes)
      end

      # The root's attributes: the direction, and the gap and wrap when set,
      # as the original reflects them.
      def root_attributes
        attrs = { "data-direction" => direction.to_s }
        attrs["data-gap"] = step(gap).to_s unless gap.nil?
        attrs["data-wrap"] = wrap.to_s.dasherize unless wrap.nil?
        super(attrs)
      end

      # The root's classes: the dictionary's, then the alignment, gap,
      # padding and overflow picked by value. The caller's classes come
      # after these and win.
      def css(element = nil, **options)
        element ? super : classnames(super, *layout_classes)
      end

      private

      def horizontal? = direction == :horizontal

      # h_align and v_align, each falling back to the alias for its axis.
      def resolved_h_align = h_align || (horizontal? ? justify : align)
      def resolved_v_align = v_align || (horizontal? ? align : justify)

      def main_align = horizontal? ? resolved_h_align : resolved_v_align
      def cross_align = horizontal? ? resolved_v_align : resolved_h_align

      def layout_classes
        [
          Style::JUSTIFY[main_align],
          Style::ITEMS[cross_align],
          Style::GAP[step(gap)],
          Style::PADDING_INLINE_START[step(padding_inline_start || padding_inline || padding)],
          Style::PADDING_INLINE_END[step(padding_inline_end || padding_inline || padding)],
          Style::PADDING_BLOCK_START[step(padding_block_start || padding_block || padding)],
          Style::PADDING_BLOCK_END[step(padding_block_end || padding_block || padding)],
          ("overflow-auto" if scrollable)
        ].compact
      end

      # The scale's own step for a value (2 for 2.0), nil off the scale.
      def step(value) = STEPS.find { _1 == value }
    end
  end
end

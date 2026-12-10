# frozen_string_literal: true

module Community
  module AstryxComponentVStack
    # V Stack: the stack fixed to a column, top to bottom. It takes the
    # stack's options, gap and padding from the spacing scale, wrapping and
    # the alignments, and the stack does the rest: its checks and its
    # classes. Only the direction is fixed, so a direction: is refused.
    # h_align (or its alias align) is the cross axis: start, center, end,
    # stretch, the default. v_align (or its alias justify) is the main
    # axis: start, center, end, between, around, evenly.
    # No JavaScript.
    #
    # Adapted from Astryx's VStack (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/VStack/VStack.tsx
    # at v0.7.22, over its Stack.
    #
    # @example Items in a column, spaced
    #   <%= astryx_component_v_stack(gap: 2) do %>
    #     <%= poetry_button(variant: :secondary) { "Cancel" } %>
    #     <%= poetry_button { "Save" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_v_stack

      OPTION_NAMES = %i[gap padding padding_inline padding_inline_start padding_inline_end padding_block padding_block_start padding_block_end wrap h_align v_align justify align scrollable as].freeze

      AGENT_RULES = [
        "Use it for items one above another; it is the stack with its direction fixed, so give it no direction:.",
        "Space children with gap:, a step of the scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10), never margins on the children.",
        "Size it with classes (w-full, max-w-md): it takes no width or height option."
      ].freeze

      option :gap, :float, doc: "The space between children: a step of the spacing scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10)."
      option :padding, :float, doc: "Padding on every edge: a step of the spacing scale."
      option :padding_inline, :float, doc: "Padding on both inline edges, over padding."
      option :padding_inline_start, :float, doc: "Padding on the inline start edge, over padding_inline and padding."
      option :padding_inline_end, :float, doc: "Padding on the inline end edge, over padding_inline and padding."
      option :padding_block, :float, doc: "Padding on the top and bottom edges, over padding."
      option :padding_block_start, :float, doc: "Padding on the top edge, over padding_block and padding."
      option :padding_block_end, :float, doc: "Padding on the bottom edge, over padding_block and padding."
      option :wrap, :symbol, doc: "Whether children wrap onto more lines: wrap or wrap_reverse; unset is nowrap."
      option :h_align, :symbol, doc: "Horizontal alignment: the cross axis (start, center, end, stretch)."
      option :v_align, :symbol, doc: "Vertical alignment: the main axis (start, center, end, between, around, evenly)."
      option :justify, :symbol, doc: "Main-axis alias, the same as v_align; v_align wins."
      option :align, :symbol, doc: "Cross-axis alias, the same as h_align; h_align wins."
      option :scrollable, :boolean, default: false, doc: "Scrolls what overflows (overflow: auto)."
      option :as, :symbol, default: :div, doc: "The element it renders as: section, ul, nav, ..."

      validates :h_align, inclusion: { in: Community::AstryxComponentStack::Component::CROSS }, allow_nil: true
      validates :v_align, inclusion: { in: Community::AstryxComponentStack::Component::MAIN }, allow_nil: true
      validates :justify, inclusion: { in: Community::AstryxComponentStack::Component::MAIN }, allow_nil: true
      validates :align, inclusion: { in: Community::AstryxComponentStack::Component::CROSS }, allow_nil: true

      part "astryx-component-v-stack", "The flex container: the stack, direction fixed to vertical",
           states: {
             "data-direction" => { condition: "always - vertical", values: [ "vertical" ] },
             "data-gap" => "set when gap: is: the step, as written on the scale",
             "data-wrap" => { condition: "set when wrap: is", values: %w[nowrap wrap wrap-reverse] }
           }

      # Refuses a direction:, which this stack fixes.
      # @api private
      def before_render
        return unless html_attributes.key?("direction")

        raise ArgumentError, "astryx_component_v_stack fixes its direction to vertical; use astryx_component_stack for another"
      end

      # The stack, with the content.
      # @api private
      def call
        render(Community::AstryxComponentStack::Component.new(direction: :vertical, **stack_options)) { content }
      end

      private

      # The options the stack takes, those given, and the page attributes.
      def stack_options
        OPTION_NAMES.to_h { [ _1, public_send(_1) ] }.compact.merge(html_attributes.to_h.symbolize_keys)
      end
    end
  end
end

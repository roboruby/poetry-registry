# frozen_string_literal: true

module Community
  module AstryxComponentStackItem
    # One item of a flex row or column, for controlling what it does there.
    # A static item (the default) keeps its own size and neither grows nor
    # shrinks; a fill item grows to take the space the others leave and
    # shares it evenly with other fill items. Every item may shrink below its
    # content (min-width and min-height 0), so a long word wraps and a
    # scrolling item can scroll. cross_align_self: overrides the stack's
    # alignment on the cross axis for this item alone. It works in any flex
    # container: an Astryx stack or a host's own
    # flex classes. scrollable: makes it a scroll region; while its content
    # overflows, a div or span item with no role is a group named by label:
    # or "Content", and a keyboard stop when nothing inside takes focus.
    #
    # Adapted from Astryx's StackItem (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/Stack/StackItem.tsx and stackItem.stylex.ts at
    # v0.7.22, its scroll region from packages/core/src/hooks/
    # StackItemScrollRegion.tsx and useScrollRegionProps.ts.
    #
    # @example A row with a fixed logo and a content column that fills
    #   <div class="flex gap-2">
    #     <%= astryx_component_stack_item { "Logo" } %>
    #     <%= astryx_component_stack_item(size: :fill) { "Content" } %>
    #   </div>
    # @example A scroll region that fills a column
    #   <div class="flex h-64 flex-col">
    #     <%= astryx_component_stack_item(size: :fill, scrollable: true, label: "Messages") { ... } %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :astryx_component_stack_item

      SIZES = %i[static fill].freeze
      CROSS_ALIGNS = %i[start center end stretch].freeze
      # A tag name: letters, digits and dashes, starting with a letter.
      TAG_NAME = /\A[a-z][a-z0-9-]*\z/i
      # The scroll region's name while it overflows, unless label: names it.
      REGION_LABEL = "Content"

      AGENT_RULES = [
        "Wrap a stack's child in astryx_component_stack_item only when it needs size: :fill, cross_align_self: or scrollable:; stack children work without it.",
        "size: :fill is the child that takes the leftover space; give a scroll region size: :fill and scrollable: true inside a stack with a set height.",
        "A scrollable item whose content holds nothing focusable is reached by keyboard on its own; give label: to name it."
      ].freeze

      use_stimulus do
        on :root, if: :region? do
          controller :"community--astryx-component-stack-item" do
            register
            value :label, from: :region_label
            value :group, from: :group?
            action :morphed, on: :"turbo:morph-element"
          end
        end
      end

      style :size, default: :static, variants: SIZES,
                   doc: "static keeps the item's own size; fill grows to take the space the other items leave."
      option :cross_align_self, :symbol, doc: "This item's cross-axis alignment over the stack's: start, center, end or stretch."
      option :scrollable, :boolean, default: false, doc: "Scrolls what overflows (overflow: auto)."
      option :as, :symbol, default: :div, doc: "The element it renders as: section, li, ul, span, ..."
      option :label, :string, doc: "Names the item: the scroll region's name while it overflows (\"Content\" otherwise) or the element's aria-label."
      option :role, :string, doc: "A role, kept as given and named only by label:."

      validates :cross_align_self, inclusion: { in: CROSS_ALIGNS }, allow_nil: true

      part "astryx-component-stack-item", "The item: a flex child that sizes, aligns and scrolls itself",
           states: {
             "data-size" => { condition: "always - the size", values: SIZES.map(&:to_s) },
             "data-cross-align-self" => { condition: "set when cross_align_self: is", values: CROSS_ALIGNS.map(&:to_s) },
             "data-scrollable" => "set when scrollable: - overflow: auto"
           }

      # Refuses a tag name that is not one.
      # @api private
      def before_render
        return if as.to_s.match?(TAG_NAME)

        raise ArgumentError, "astryx_component_stack_item as: #{as.inspect} is not a tag name"
      end

      # The element, holding the content.
      # @api private
      def call
        element_tag(as, content || "", **root_attributes)
      end

      # The size, alignment and scroll state for the stylesheet, and the
      # host's role and name. A scroll region the controller names gets its
      # name only while it overflows.
      # @api private
      def root_attributes
        super({
          "data-size" => size.to_s,
          "data-cross-align-self" => cross_align_self&.to_s,
          "data-scrollable" => ("" if scrollable),
          "role" => role.presence,
          "aria-label" => (label.presence unless region?)
        }.compact)
      end

      # Whether the controller watches the overflow: a scrollable div or
      # span the host gave no role.
      def region? = scrollable && %i[div span].include?(as.to_sym) && role.blank?

      # The name the region takes while it is a group.
      def region_label = label.presence || REGION_LABEL

      # The controller always names the region it watches.
      def group? = true
    end
  end
end

# frozen_string_literal: true

module Community
  module AstryxComponentSection
    # A page region: an outer box that takes the host's size classes and
    # reaches out over the padding of the container it sits in (an Astryx
    # card or another section), and a painted box inside it with the fill,
    # the dividers and the padding. The outer box reaches out on the inline
    # sides always, at the top only as its parent's first child and at the
    # bottom only as its last, so a band inside a card meets the card's
    # edges. The painted box publishes the padding it resolved as
    # --astryx-container-padding-*, which a section inside it reaches out
    # over in turn. Padding resolves per edge, the most specific given
    # winning: the edge, then its axis, then padding. With none, an edge
    # takes the theme's section tokens, then the padding of the nearest
    # section around it that set one, then the theme's shorthand, then
    # step 4. The painted box also publishes the layout insets a layout's
    # parts inside it pad with (--astryx-layout-padding-outer-x, -outer-y,
    # -inner-x, -inner-y): padding:'s step, else the inline-start and
    # block-start edges of the theme's chain. The per-edge options pad the
    # section alone and leave them, as the original's do. No JavaScript.
    #
    # Adapted from Astryx's Section (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx,
    # packages/core/src/Section/Section.tsx at v0.7.22, its padding from
    # packages/core/src/Layout/padding.stylex.ts and container.stylex.ts.
    # The original's width, height, maxWidth and minHeight take runtime
    # values into an inline style; here they are the host's classes (w-80,
    # h-64, max-w-screen-xl, min-h-64), and the fill a minimum height turns
    # on is fills_min_height: true.
    #
    # @example A settings group, ruled off from the next
    #   <%= astryx_component_section(padding: 5, dividers: [:bottom]) do %>
    #     <h4 class="text-sm font-semibold">Account</h4>
    #     <p class="text-sm text-muted-foreground">Manage your profile, email, and password.</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_section

      VARIANTS = %i[section transparent muted].freeze
      DIVIDERS = %i[top bottom start end].freeze
      # The spacing scale's steps, for every padding.
      STEPS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze

      AGENT_RULES = [
        "Use a section for a region of a page (a settings group, a form section, a sidebar area); use a card for a discrete item.",
        "Start with the default variant; muted calls attention to one region. Rule off same-background sections with dividers: [:bottom].",
        "Every padding takes a step of the scale: 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10. padding: 0 puts content edge to edge.",
        "Size the section with classes (w-80, max-w-screen-xl mx-auto, h-64); with a min-h-* class pass fills_min_height: true.",
        "Inside an Astryx card or another section it reaches their edges by itself: never cancel their padding with margins."
      ].freeze

      option :variant, :symbol, default: :section,
                                doc: "The fill: section is the theme's background, muted its muted wash, transparent none."
      option :dividers, ActiveModel::Type::Value.new, default: [],
                                                       doc: "The sides that draw a 1px rule: any of top, bottom, start, end."
      option :padding, :float, doc: "Padding on every edge: a step of the spacing scale. Unset, the theme's section padding."
      option :padding_inline, :float, doc: "Padding on both inline edges, over padding."
      option :padding_inline_start, :float, doc: "Padding on the inline start edge (left in a left-to-right page), over padding_inline and padding."
      option :padding_inline_end, :float, doc: "Padding on the inline end edge, over padding_inline and padding."
      option :padding_block, :float, doc: "Padding on the top and bottom edges, over padding."
      option :padding_block_start, :float, doc: "Padding on the top edge, over padding_block and padding."
      option :padding_block_end, :float, doc: "Padding on the bottom edge, over padding_block and padding."
      option :fills_min_height, :boolean, default: false,
                                          doc: "The painted box grows to the height a min-h-* class gives the section."

      validates :variant, inclusion: { in: VARIANTS }
      validates :padding, :padding_inline, :padding_inline_start, :padding_inline_end,
                :padding_block, :padding_block_start, :padding_block_end, inclusion: { in: STEPS }, allow_nil: true
      validate :dividers_on_known_sides

      part "astryx-component-section", "The outer box: the host's classes land here, and it reaches out over its container's padding"
      part "astryx-component-section-container", "The painted box: the fill, the dividers and the padding, which it publishes as --astryx-container-padding-*",
           states: { "data-variant" => { condition: "always - the variant", values: VARIANTS.map(&:to_s) } }

      # The outer box holding the painted box, which holds the content.
      # @api private
      def call
        painted = element_tag(:div, content || "", **element_attributes(:container, { "class" => container_classes, "data-variant" => variant.to_s }))
        element_tag(:div, painted, **root_attributes)
      end

      # The root's classes: the dictionary's, then the column a minimum
      # height fills. The caller's classes come after these and win.
      def css(element = nil, **options)
        element || !fills_min_height ? super : classnames(super, Style::FILL_ROOT)
      end

      private

      # The painted box's classes: the fill, the dividers, the padding of
      # each edge given one, and the padding a section inside falls back to.
      def container_classes
        classnames(
          css(:container),
          Style::FILL[variant],
          *divider_sides.map { Style::DIVIDER[_1] },
          (Style::DIVIDER_COLOR if divider_sides.any?),
          (Style::FILL_CONTAINER if fills_min_height),
          *padding_classes
        )
      end

      def padding_classes
        [
          Style::INLINE_START[step(padding_inline_start || padding_inline || padding)],
          Style::INLINE_END[step(padding_inline_end || padding_inline || padding)],
          Style::BLOCK_START[step(padding_block_start || padding_block || padding)],
          Style::BLOCK_END[step(padding_block_end || padding_block || padding)],
          Style::PROPAGATED[step(padding)],
          Style::STEP[step(padding)]
        ].compact
      end

      def divider_sides = Array(dividers).map { _1.to_s.to_sym }.uniq

      def dividers_on_known_sides
        unknown = divider_sides - DIVIDERS
        errors.add(:dividers, "names sides it cannot rule: #{unknown.join(", ")} (any of #{DIVIDERS.join(", ")})") if unknown.any?
      end

      # The scale's own step for a value (2 for 2.0), nil off the scale.
      def step(value) = STEPS.find { _1 == value }
    end
  end
end

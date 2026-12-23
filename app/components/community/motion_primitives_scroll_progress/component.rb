# frozen_string_literal: true

module Community
  module MotionPrimitivesScrollProgress
    # A four pixel bar that grows from the left edge as the reader scrolls
    # the page, an element that scrolls inside it (container:) or past one
    # element (target:), trailing the scroll on the original's spring. The
    # tracking is Poetry's own scroll progress; this item restyles its bar.
    #
    # Adapted from Motion Primitives' scroll-progress (MIT, Copyright (c)
    # 2024 ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example In a layout
    #   <%= motion_primitives_scroll_progress %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_scroll_progress

      AGENT_RULES = [
        "Use one per page, for long reading; it is decorative. color: takes any CSS colour."
      ].freeze

      # The original's spring.
      SPRING = { stiffness: 200, damping: 50 }.freeze

      option :container, :string, doc: "The id of the element that scrolls, the original's containerRef; the page when blank."
      option :target, :string, doc: "The id of the element whose scroll the bar follows; the page when blank."
      option :position, :symbol, default: :top, doc: "top or bottom pins the bar to the viewport edge; inline leaves it in place."
      option :spring, ActiveModel::Type::Value.new, default: SPRING,
                      doc: "The spring the bar trails the scroll on: { stiffness:, damping:, mass: } or a " \
                           "poetry-motion spring token; nil follows the scroll exactly."
      option :color, :string, default: "var(--foreground)", doc: "The bar's colour, any CSS colour."

      validates :position, inclusion: { in: %i[top bottom inline] }

      part "motion-primitives-scroll-progress", "The bar"

      def call
        render Poetry::Motion::ScrollProgress::Component.new(
          container: container, target: target, spring: spring, position: position,
          class: css(:bar, class: @html_attributes[:class]),
          "data-slot": "motion-primitives-scroll-progress",
          style: "--mpsp-color: #{color}"
        )
      end
    end
  end
end

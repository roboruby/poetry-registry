# frozen_string_literal: true

module Community
  module MotionPrimitivesScrollProgress
    # A four pixel bar that grows from the left edge as the reader scrolls
    # the page (or one element, with target:). The scroll tracking is
    # Poetry's own scroll progress; this item restyles its bar.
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

      option :target, :string, doc: "The id of the element whose scroll the bar follows; the page when blank."
      option :position, :symbol, default: :top, doc: "top or bottom pins the bar to the viewport edge; inline leaves it in place."
      option :color, :string, default: "var(--foreground)", doc: "The bar's colour, any CSS colour."

      validates :position, inclusion: { in: %i[top bottom inline] }

      part "motion-primitives-scroll-progress", "The bar"

      def call
        render Poetry::Motion::ScrollProgress::Component.new(
          target: target, position: position, class: css(:bar),
          "data-slot": "motion-primitives-scroll-progress",
          style: "--mpsp-color: #{color}"
        )
      end
    end
  end
end

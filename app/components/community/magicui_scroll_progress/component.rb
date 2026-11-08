# frozen_string_literal: true

module Community
  module MagicuiScrollProgress
    # A one pixel bar pinned to the top of the viewport, filled with a
    # three colour gradient, that grows from the left as the reader scrolls
    # the page (or one element, with target:). The scroll tracking is
    # Poetry's own scroll progress; this item restyles its bar.
    #
    # Adapted from Magic UI's scroll-progress (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example In a layout
    #   <%= magicui_scroll_progress %>
    class Component < Poetry::Core::Component
      helper :magicui_scroll_progress

      AGENT_RULES = [
        "Use one per page, for long reading; it is decorative. from:, via: and to: take any CSS colour."
      ].freeze

      option :target, :string, doc: "The id of the element whose scroll the bar follows; the page when blank."
      option :position, :symbol, default: :top, doc: "top or bottom pins the bar to the viewport edge; inline leaves it in place."
      option :from, :string, default: "var(--chart-1)", doc: "The gradient's first colour."
      option :via, :string, default: "var(--chart-3)", doc: "The gradient's middle colour."
      option :to, :string, default: "var(--chart-5)", doc: "The gradient's last colour."

      validates :position, inclusion: { in: %i[top bottom inline] }

      part "magicui-scroll-progress", "The gradient bar"

      def call
        render Poetry::Motion::ScrollProgress::Component.new(
          target: target, position: position, class: css(:bar),
          "data-slot": "magicui-scroll-progress",
          style: "--msp-from: #{from}; --msp-via: #{via}; --msp-to: #{to}"
        )
      end
    end
  end
end

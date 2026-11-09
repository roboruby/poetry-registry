# frozen_string_literal: true

module Community
  module LucideAnimatedChartNoAxesColumnDecreasing
    # The Lucide chart-no-axes-column-decreasing icon, animated: each of its columns shrinking in height draws
    # out and fades, then draws back in, staggered by 0.1s. It renders at rest
    # and animates with CSS on hover or keyboard focus, or while a host element
    # marked data-lucide-animated-host is hovered or focused (trigger: :host),
    # or while a script sets data-animate="true". Decorative: hidden from
    # assistive technology, so the link or button around it carries the label.
    #
    # Adapted from lucide-animated/chart-no-axes-column-decreasing (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_chart_no_axes_column_decreasing(size: 20, trigger: :host) %> Compare results
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_chart_no_axes_column_decreasing

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-chart-no-axes-column-decreasing", "The inline root holding the svg"
      part "lucide-animated-chart-no-axes-column-decreasing-first", "The first bar, which draws out and back in with no delay"
      part "lucide-animated-chart-no-axes-column-decreasing-second", "The second bar, which does the same 0.1s later"
      part "lucide-animated-chart-no-axes-column-decreasing-third", "The third bar, which does the same 0.2s later"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-chart-no-axes-column-decreasing", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end

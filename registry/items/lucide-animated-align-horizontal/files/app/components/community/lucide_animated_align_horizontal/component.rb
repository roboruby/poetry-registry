# frozen_string_literal: true

module Community
  module LucideAnimatedAlignHorizontal
    # The Lucide align-horizontal icon, animated: bar narrows while the two rails slide in and shorten on hover or focus.
    # It renders at rest and animates with CSS on hover or keyboard focus,
    # or while a host element marked data-lucide-animated-host is hovered
    # or focused (trigger: :host), or while a script sets
    # data-animate="true". Decorative: hidden from assistive technology, so
    # the link or button around it carries the label.
    #
    # Adapted from lucide-animated/align-horizontal (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_align_horizontal(size: 16, trigger: :host) %> Align horizontally
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_align_horizontal

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-align-horizontal", "The inline root holding the svg"
      part "lucide-animated-align-horizontal-bar", "The centre bar, which narrows"
      part "lucide-animated-align-horizontal-left", "The left rail, which slides right and shortens"
      part "lucide-animated-align-horizontal-right", "The right rail, which slides left and shortens"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-align-horizontal", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end

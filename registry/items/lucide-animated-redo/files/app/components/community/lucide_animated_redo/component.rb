# frozen_string_literal: true

module Community
  module LucideAnimatedRedo
    # The Lucide redo icon, animated: the arrowhead nudges up and left and tilts while the arc shortens from its far end and grows back. It renders at rest and
    # animates with CSS on hover or keyboard focus, or while a host element
    # marked data-lucide-animated-host is hovered or focused (trigger: :host),
    # or while a script sets data-animate="true". Decorative: hidden from
    # assistive technology, so the link or button around it carries the label.
    #
    # Adapted from lucide-animated/redo (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_redo(size: 20, trigger: :host) %> Redo
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_redo

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-redo", "The inline root holding the svg"
      part "lucide-animated-redo-arrow", "The arrowhead, which nudges and tilts and returns"
      part "lucide-animated-redo-arc", "The arc, which shortens from its far end and grows back"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-redo", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end

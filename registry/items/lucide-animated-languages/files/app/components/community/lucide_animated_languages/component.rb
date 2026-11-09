# frozen_string_literal: true

module Community
  module LucideAnimatedLanguages
    # The Lucide languages icon, animated: the six strokes draw in with staggered delays. It
    # renders at rest and animates with CSS on hover or keyboard focus, or
    # while a host element marked data-lucide-animated-host is hovered or
    # focused (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/languages (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_languages(size: 20, trigger: :host) %> Change language
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_languages

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-languages", "The inline root holding the svg"
      part "lucide-animated-languages-cross", "The crossing stroke of the left glyph, delayed 0.3s"
      part "lucide-animated-languages-slash", "The diagonal of the left glyph, delayed 0.2s"
      part "lucide-animated-languages-bar", "The top bar of the left glyph, delayed 0.1s"
      part "lucide-animated-languages-tick", "The small tick above the bar, which starts at once"
      part "lucide-animated-languages-a", "The A of the right glyph, delayed 0.3s"
      part "lucide-animated-languages-a-bar", "The crossbar of the A, delayed 0.3s"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-languages", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end

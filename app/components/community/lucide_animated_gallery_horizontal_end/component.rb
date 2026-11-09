# frozen_string_literal: true

module Community
  module LucideAnimatedGalleryHorizontalEnd
    # The Lucide gallery-horizontal-end icon, animated: the two slide edges beside the card slide in from the left and fade up, the nearer one first. It
    # renders at rest and animates with CSS on hover or keyboard focus, or
    # while a host element marked data-lucide-animated-host is hovered or
    # focused (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/gallery-horizontal-end (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_gallery_horizontal_end(size: 20, trigger: :host) %> Next slide
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_gallery_horizontal_end

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-gallery-horizontal-end", "The inline root holding the svg"
      part "lucide-animated-gallery-horizontal-end-near", "The inner slide edge (M6 5v14), which slides in 4px and fades up"
      part "lucide-animated-gallery-horizontal-end-far", "The outer slide edge (M2 7v10), which slides in 2px and fades up a quarter second later"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-gallery-horizontal-end", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end

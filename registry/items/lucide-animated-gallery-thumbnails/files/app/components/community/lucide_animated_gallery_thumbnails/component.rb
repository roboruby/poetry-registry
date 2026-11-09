# frozen_string_literal: true

module Community
  module LucideAnimatedGalleryThumbnails
    # The Lucide gallery-thumbnails icon, animated: the four thumbnail dots under the frame fade in one after another from left to right. It
    # renders at rest and animates with CSS on hover or keyboard focus, or
    # while a host element marked data-lucide-animated-host is hovered or
    # focused (trigger: :host), or while a script sets data-animate="true".
    # Decorative: hidden from assistive technology, so the link or button
    # around it carries the label.
    #
    # Adapted from lucide-animated/gallery-thumbnails (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_gallery_thumbnails(size: 20, trigger: :host) %> View gallery
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_gallery_thumbnails

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-gallery-thumbnails", "The inline root holding the svg"
      part "lucide-animated-gallery-thumbnails-dot-1", "Thumbnail dot 1, which fades in 0.15s after the hover starts"
      part "lucide-animated-gallery-thumbnails-dot-2", "Thumbnail dot 2, which fades in 0.3s after the hover starts"
      part "lucide-animated-gallery-thumbnails-dot-3", "Thumbnail dot 3, which fades in 0.45s after the hover starts"
      part "lucide-animated-gallery-thumbnails-dot-4", "Thumbnail dot 4, which fades in 0.6s after the hover starts"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-gallery-thumbnails", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width
    end
  end
end

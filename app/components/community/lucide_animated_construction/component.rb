# frozen_string_literal: true

module Community
  module LucideAnimatedConstruction
    # The Lucide construction icon, animated: the barrier's diagonal stripes
    # scroll sideways, one stripe width a second, for as long as it is
    # triggered. It renders at rest and animates with CSS on hover or
    # keyboard focus, or while a host element marked
    # data-lucide-animated-host is hovered or focused (trigger: :host), or
    # while a script sets data-animate="true". Decorative: hidden from
    # assistive technology, so the link or button around it carries the
    # label.
    #
    # The original fills the barrier with an SVG pattern and animates the
    # pattern's x attribute, which CSS cannot reach. This port draws the same
    # pattern tiles as clipped stripe groups inside a clip of the barrier
    # rect and translates them instead. Its clip ids are unique per render.
    #
    # Adapted from lucide-animated/construction (MIT, Copyright (c) 2024-2026
    # pqoqubbw), https://github.com/pqoqubbw/icons.
    #
    # @example In a button that runs it on hover and focus
    #   <%= poetry_button(variant: :outline, data: { lucide_animated_host: true }) do %>
    #     <%= lucide_animated_construction(size: 16, trigger: :host) %> Track progress
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :lucide_animated_construction

      AGENT_RULES = [
        "The icon is decorative: label the link or button around it.",
        "trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused."
      ].freeze

      # Pattern tiles, 6 units wide, that cover the barrier (x 2 to 22) at
      # every point of the 6-unit scroll.
      TILE_OFFSETS = [ -6, 0, 6, 12, 18 ].freeze

      option :size, :integer, default: 28, doc: "Width and height in px."
      option :stroke_width, :float, default: 2.0, doc: "The stroke width in viewBox units."
      option :trigger, :symbol, default: :self,
                                doc: ":self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused."

      part "lucide-animated-construction", "The inline root holding the svg"
      part "lucide-animated-construction-stripes", "The barrier's stripe tiles, which scroll 6 units a second"

      private

      def root_attributes
        super("data-slot" => "lucide-animated-construction", "data-trigger" => trigger_name)
      end

      def trigger_name = trigger.to_s == "host" ? "host" : "self"

      def stroke = stroke_width % 1 == 0 ? stroke_width.to_i : stroke_width

      def base_id = @base_id ||= poetry_instance_id("lucide-animated-construction")

      def tile_clip_id = "#{base_id}-tile"

      def barrier_clip_id = "#{base_id}-barrier"
    end
  end
end

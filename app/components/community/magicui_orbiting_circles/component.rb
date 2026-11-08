# frozen_string_literal: true

module Community
  module MagicuiOrbitingCircles
    # Circles that travel around a shared center: each item rides a CSS
    # keyframe loop, spaced evenly around the ring by its place in the
    # list, over an optional faint ring drawn at the same radius. The root
    # covers its nearest positioned ancestor and centers on it, so several
    # orbits in one container stack into concentric rings. Reduced motion
    # holds every item still at its starting place on the ring.
    #
    # Adapted from Magic UI's orbiting-circles (MIT, Copyright (c) Magic
    # UI), https://github.com/magicuidesign/magicui. The original's
    # variables take orbit- names here, so the wrapper's radius can no
    # longer shadow the theme's --radius inside the items.
    #
    # @example Two rings, the inner one reversed and twice as fast
    #   <div class="relative flex h-125 w-full items-center justify-center overflow-hidden">
    #     <%= magicui_orbiting_circles(icon_size: 40) do |orbit| %>
    #       <% orbit.with_item { poetry_icon(name: :sparkles, class: "size-full") } %>
    #       <% orbit.with_item { poetry_icon(name: :"hard-drive", class: "size-full") } %>
    #     <% end %>
    #     <%= magicui_orbiting_circles(icon_size: 30, radius: 100, reverse: true, speed: 2) do |orbit| %>
    #       <% orbit.with_item { poetry_icon(name: :"message-circle", class: "size-full") } %>
    #     <% end %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :magicui_orbiting_circles

      AGENT_RULES = [
        "Render it inside a positioned container that sets the height (relative flex items-center justify-center, " \
        "overflow-hidden when the ring is wider than the space); class: \"relative h-96\" gives one orbit its own stage.",
        "Each with_item block is one traveller sized by icon_size:; keep the items decorative, or give each its own " \
        "accessible name, since they never stop moving except under reduced motion."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      # with_item needs its content block, stated statically.
      SLOT_REQUIRED_CONTENT = { item: "the orbiting content" }.freeze

      renders_many :items,
                   doc: "One traveller on the ring: an icon, a logo or an avatar, as the block. Items space " \
                        "evenly around the ring in the order they are declared.",
                   renders: lambda { |&block|
                     raise ArgumentError, "MagicuiOrbitingCircles with_item requires a content block" unless block

                     orbiters << block
                     nil
                   }

      option :radius, :integer, default: 160, doc: "The ring's radius in pixels."
      option :icon_size, :integer, default: 30, doc: "Each item's width and height in pixels."
      option :duration, :float, default: 20, doc: "Seconds for one lap at speed 1."
      option :speed, :float, default: 1, doc: "Divides the duration: 2 makes the lap twice as fast."
      option :reverse, :boolean, default: false, doc: "Travels counterclockwise."
      option :path, :boolean, default: true, doc: "Draws the faint ring the items travel on."

      part "magicui-orbiting-circles", "The root, covering its positioned container and centering the ring on it"
      part "magicui-orbiting-circles-path", "The decorative SVG ring at the orbit's radius (path: true)"
      part "magicui-orbiting-circles-item", "One round traveller on the ring, holding an item's content",
           vars: {
             "--orbit-angle" => "the item's starting angle on the ring",
             "--orbit-radius" => "the ring's radius",
             "--orbit-duration" => "seconds for one lap",
             "--orbit-icon-size" => "the item's width and height"
           }

      # Enforces at least one item and a lap that takes some time.
      # @api private
      def before_render
        raise ArgumentError, "MagicuiOrbitingCircles requires at least one with_item" unless items?
        return if duration.to_f.positive? && speed.to_f.positive?

        raise ArgumentError, "MagicuiOrbitingCircles duration: and speed: must be greater than 0"
      end

      private

      # The item blocks in declaration order.
      def orbiters
        @orbiters ||= []
      end

      # One traveller's markup: its place on the ring and the loop's timing
      # as variables the keyframe reads.
      def orbiter_attributes(index)
        angle = 360.0 / orbiters.size * index
        style = "--orbit-duration: #{css_number(duration / speed)}s; --orbit-radius: #{radius}px; " \
                "--orbit-angle: #{css_number(angle)}deg; --orbit-icon-size: #{icon_size}px"
        element_attributes(:item, { "class" => reverse ? css(:item, class: css(:item_reverse)) : css(:item),
                                   "style" => style })
      end

      # A number as CSS writes it: 20 rather than 20.0.
      def css_number(value) = format("%g", value.round(4))
    end
  end
end

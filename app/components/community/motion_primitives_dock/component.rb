# frozen_string_literal: true

module Community
  module MotionPrimitivesDock
    # A macOS-style dock: a soft rounded panel of round icon buttons that
    # swell toward the pointer, the nearest most, each showing its label
    # above it on hover or keyboard focus. The panel scrolls sideways when
    # it is wider than its space. The swell is Poetry's own dock motion,
    # which renders the items at rest on the server and leaves touch and
    # reduced motion there; the label counter-scales so its text stays its
    # own size while the item grows under it.
    #
    # Adapted from Motion-Primitives' dock (MIT, Copyright (c) 2024 ibelick),
    # https://github.com/ibelick/motion-primitives.
    #
    # @example A launcher
    #   <%= motion_primitives_dock(label: "Application dock") do |dock| %>
    #     <% dock.with_item(label: "Home", href: "/") { poetry_icon(name: :house) } %>
    #     <% dock.with_item(label: "Email") { poetry_icon(name: :mail) } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_dock

      SPRINGS = %i[gentle snappy bouncy].freeze

      AGENT_RULES = [
        "Each with_item is one control: label: is its accessible name and the text shown above it; href: makes " \
        "it a link, without one it is a button. The block is its icon, a poetry_icon.",
        "Leave room above the dock for the swell and the label; the dock keeps 3rem of its own."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      # with_item needs its icon block, stated statically.
      SLOT_REQUIRED_CONTENT = { item: "the item's icon" }.freeze

      renders_many :items,
                   doc: "One dock item: label: (its name, shown above it on hover or focus), href: (a link; " \
                        "omitted, a button), and the icon as the block.",
                   renders: lambda { |label:, href: nil, **attrs, &block|
                     raise ArgumentError, "MotionPrimitivesDock with_item requires an icon block" unless block

                     entries << { label: label, href: href, attrs: attrs, icon: block }
                     nil
                   }

      option :label, :string, default: "Application dock", doc: "The dock's accessible name."
      option :magnification, :float, default: 1.5, doc: "The scale of the item right under the pointer."
      option :distance, :integer, default: 150, doc: "How far, in pixels, the swell reaches from the pointer."
      option :spring, :symbol, default: :snappy, doc: "The spring the items follow: gentle, snappy or bouncy."
      option :animate, :boolean, default: true, doc: "Turns the swell off; the dock renders the same at rest."

      validates :spring, inclusion: { in: SPRINGS }

      part "motion-primitives-dock", "The sideways scroller holding the panel, with room above it for the swell"
      part "motion-primitives-dock-item", "One round link or button that swells toward the pointer"
      part "motion-primitives-dock-icon", "The item's icon"
      part "motion-primitives-dock-label", "The item's name above it, shown on hover or keyboard focus"

      # Enforces at least one item.
      # @api private
      def before_render
        raise ArgumentError, "MotionPrimitivesDock requires at least one with_item" unless items?
      end

      private

      # The item definitions in declaration order.
      def entries
        @entries ||= []
      end

      # The panel: Poetry's dock, restyled to the original's panel.
      def panel
        Poetry::Motion::Dock::Component.new(label:, magnification:, distance:, spring:, animate:,
                                            class: css(:panel))
      end

      # One item: a link when it has an href, a button otherwise.
      def item_tag(entry)
        body = safe_join([
          element_tag(:span, capture(&entry[:icon]), **element_attributes(:icon, { "aria-hidden" => "true" })),
          element_tag(:span, entry[:label], **element_attributes(:label, { "aria-hidden" => "true" }))
        ])
        own = { "aria-label" => entry[:label] }
        own = entry[:href] ? own.merge("href" => entry[:href]) : own.merge("type" => "button")
        extra = entry[:attrs].transform_keys(&:to_s)
        extra_class = extra.delete("class")
        attrs = element_attributes(:item, own.merge(extra))
        attrs["class"] = css(:item, class: extra_class) if extra_class
        element_tag(entry[:href] ? :a : :button, body, **attrs)
      end
    end
  end
end

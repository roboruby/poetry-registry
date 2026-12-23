# frozen_string_literal: true

module Community
  module MotionPrimitivesDock
    # A macOS-style dock: a soft rounded panel of round icon buttons that
    # grow toward the pointer, the nearest most, pushing their neighbours
    # aside, each showing its label above it on hover or keyboard focus. The
    # dock is as tall as its panel at rest and springs taller while the
    # pointer or the focus is in it, for the items and labels to rise into;
    # it scrolls sideways when it is wider than its space. The growth is
    # Poetry's own dock motion, which renders the items at rest on the
    # server and leaves touch and reduced motion there.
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

      include Poetry::Motion::Options

      CONTROLLER = :"community--motion-primitives-dock"
      # The original's spring.
      SPRING = { stiffness: 150, damping: 12, mass: 0.1 }.freeze
      # An item's width at rest, and the least the dock grows to.
      ITEM = 40
      RAISED = 128

      AGENT_RULES = [
        "Each with_item is one control: label: is its accessible name and the text shown above it; href: makes " \
        "it a link, without one it is a button. The block is its icon, a poetry_icon.",
        "The dock grows upward while it is in use: place it at the bottom of a box with room above it, or give its " \
        "box a height (h-32), so what is around it does not move."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      # with_item needs its icon block, stated statically.
      SLOT_REQUIRED_CONTENT = { item: "the item's icon" }.freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :rest, from: :panel_height
            value :raised, from: :raised_height
            value :spring, from: :spring_value
          end
        end
      end

      renders_many :items,
                   doc: "One dock item: label: (its name, shown above it on hover or focus), href: (a link; " \
                        "omitted, a button), and the icon as the block.",
                   renders: lambda { |label:, href: nil, **attrs, &block|
                     raise ArgumentError, "MotionPrimitivesDock with_item requires an icon block" unless block

                     entries << { label: label, href: href, attrs: attrs, icon: block }
                     nil
                   }

      option :label, :string, default: "Application dock", doc: "The dock's accessible name."
      option :magnification, :float, default: 2.0, doc: "How many times its width the item right under the pointer grows to."
      option :distance, :integer, default: 150, doc: "How far, in pixels, the swell reaches from the pointer."
      option :panel_height, :integer, default: 64, doc: "The panel's height in pixels, and the dock's at rest."
      motion_options spring: SPRING

      part "motion-primitives-dock", "The sideways scroller holding the panel, as tall as the panel until it is in use",
           vars: { "--motion-primitives-dock-panel" => "the panel's height",
                   "--motion-primitives-dock-height" => "the dock's height while it is in use, or on its way back" }
      part "motion-primitives-dock-item", "One round link or button that swells toward the pointer"
      part "motion-primitives-dock-icon", "The item's icon"
      part "motion-primitives-dock-label", "The item's name above it, shown on hover or keyboard focus"

      # Enforces at least one item.
      # @api private
      def before_render
        raise ArgumentError, "MotionPrimitivesDock requires at least one with_item" unless items?

        ensure_motion_options!
        ensure_within!(:panel_height, 40..200)
      end

      def root_attributes
        attributes = super
        attributes["style"] = [ "--motion-primitives-dock-panel: #{panel_height}px", attributes["style"] ].compact_blank.join("; ")
        attributes
      end

      private

      # The item definitions in declaration order.
      def entries
        @entries ||= []
      end

      # How tall the dock grows: room for the largest item and its label, as the original works it out.
      def raised_height
        widest = ITEM * magnification
        [ RAISED, (widest * 1.5 + 4).ceil ].max
      end

      # The panel: Poetry's dock, restyled to the original's panel.
      def panel
        Poetry::Motion::Dock::Component.new(label:, magnification:, distance:, spring:, animate:, reflow: true,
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

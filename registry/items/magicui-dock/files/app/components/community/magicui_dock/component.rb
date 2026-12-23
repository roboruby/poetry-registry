# frozen_string_literal: true

module Community
  module MagicuiDock
    # A macOS-style dock: a frosted rounded bar of round icons that grow
    # toward the pointer, the nearest most, pushing their neighbours aside.
    # The bar and its spacing come from the original; the growth is Poetry's
    # own dock motion on the original's spring, which renders the items at
    # rest on the server and leaves touch and reduced motion there. Each
    # direct child is one item and should be a link or button with an
    # accessible name; its own class sets its size, and
    # data-dock-magnification on it its own scale.
    #
    # Adapted from Magic UI's dock (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A launcher
    #   <%= magicui_dock(label: "Apps") do %>
    #     <a href="/mail" aria-label="Mail" class="flex size-10 items-center justify-center rounded-full"><%= poetry_icon(name: :mail) %></a>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_dock

      DIRECTIONS = %i[top middle bottom].freeze
      # The original's spring.
      SPRING = { stiffness: 150, damping: 12, mass: 0.1 }.freeze

      AGENT_RULES = [
        "Each direct child is one item: a link or button with an accessible name, about 40px square (size-10). " \
        "A poetry_separator(orientation: :vertical) between groups is not an item and stays still.",
        "Leave room around the dock for the swell: items grow past the bar and the row widens. An item's size " \
        "is its class; data-dock-magnification on it sets its own scale."
      ].freeze

      requires_content "the items, each a direct child"

      option :label, :string, doc: "The navigation's accessible name."
      option :direction, :symbol, default: :middle, doc: "Where items sit on the bar's cross axis: top, middle or bottom."
      option :magnification, :float, default: 1.5, doc: "The scale of the item under the pointer."
      option :distance, :integer, default: 140, doc: "How far, in pixels, the swell reaches from the pointer."
      option :spring, ActiveModel::Type::Value.new, default: SPRING,
                      doc: "The items' spring: { stiffness:, damping:, mass: } or a poetry-motion spring token."
      option :animate, :boolean, default: true, doc: "Turns the swell off; the dock renders the same at rest."

      validates :direction, inclusion: { in: DIRECTIONS }

      part "magicui-dock", "The wrapper centering the frosted bar"

      def before_render
        ensure_content!
      end

      def call
        tag.div(**root_attributes) do
          render(Poetry::Motion::Dock::Component.new(
            label:, magnification:, distance:, spring:, animate:, reflow: true,
            class: class_names(css(:bar), css(direction))
          )) { content }
        end
      end
    end
  end
end

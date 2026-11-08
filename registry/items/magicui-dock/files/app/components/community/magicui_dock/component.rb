# frozen_string_literal: true

module Community
  module MagicuiDock
    # A macOS-style dock: a frosted rounded bar of round icons that swell
    # toward the pointer, the nearest most. The bar and its spacing come
    # from the original; the swell is Poetry's own dock motion, which renders
    # the items at rest on the server and leaves touch and reduced motion
    # there. Each direct child is one item and should be a link or button
    # with an accessible name.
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

      AGENT_RULES = [
        "Each direct child is one item: a link or button with an accessible name, about 40px square (size-10). " \
        "A poetry_separator(orientation: :vertical) between groups is not an item and stays still.",
        "Leave room around the dock for the swell; items scale past their box without moving others."
      ].freeze

      requires_content "the items, each a direct child"

      option :label, :string, doc: "The navigation's accessible name."
      option :direction, :symbol, default: :middle, doc: "Where items sit on the bar's cross axis: top, middle or bottom."
      option :magnification, :float, default: 1.5, doc: "The scale of the item under the pointer."
      option :distance, :integer, default: 140, doc: "How far, in pixels, the swell reaches from the pointer."
      option :animate, :boolean, default: true, doc: "Turns the swell off; the dock renders the same at rest."

      validates :direction, inclusion: { in: DIRECTIONS }

      part "magicui-dock", "The wrapper centering the frosted bar"

      def before_render
        ensure_content!
      end

      def call
        tag.div(**root_attributes) do
          render(Poetry::Motion::Dock::Component.new(
            label:, magnification:, distance:, animate:,
            class: class_names(css(:bar), css(direction))
          )) { content }
        end
      end
    end
  end
end

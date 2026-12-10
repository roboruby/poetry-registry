# frozen_string_literal: true

module Community
  module CultUiDock
    # A macOS-style dock at the bottom of its container: a soft bar of
    # square cards, each an image as a small round chip over a blurred glow
    # of itself, and dividers between groups. Cards near the pointer widen,
    # 40px at rest and 80px under the pointer, falling off over 150px, and
    # push their neighbours aside; the swell is Poetry's dock motion, which
    # renders the cards at rest and leaves touch and reduced motion there.
    # A click on a card opens it: it bounces until clicked again, its image
    # gives way to its open icon (the block), and a dot shows under it. A
    # divider can be dragged up and down.
    #
    # Adapted from cult-ui's dock (MIT, Copyright (c) 2023 Jordan-Gilliam),
    # https://github.com/nolly-studio/cult-ui.
    #
    # @example A launcher
    #   <div class="relative h-64">
    #     <%= cult_ui_dock(label: "Apps") do |dock| %>
    #       <% dock.with_card(src: image_url("mail.png"), label: "Mail") { poetry_icon(name: :mail, class: "size-8") } %>
    #       <% dock.with_divider %>
    #       <% dock.with_card(src: image_url("notes.png"), label: "Notes") { poetry_icon(name: :notebook, class: "size-8") } %>
    #     <% end %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :cult_ui_dock

      CONTROLLER = :"community--cult-ui-dock"

      # The swell: a card is 40px at rest and twice that under the pointer, within 150px of it.
      MAGNIFICATION = 2.0
      DISTANCE = 150
      SPRING = { stiffness: 150, damping: 12, mass: 0.1 }.freeze

      AGENT_RULES = [
        "The dock is absolutely placed at the bottom centre of its container: give that container " \
        "position (relative) and a height, with room above the dock for the cards to grow and bounce.",
        "Each with_card is one button: src: is its image, label: its accessible name, and the block its " \
        "open icon, shown in place of the image while the card is open. with_divider separates groups."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { card: "at least one card" }.freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :morphed, on: "turbo:morph-element"
          end
        end
        on :card do
          controller CONTROLLER do
            target :card
            action :toggle, on: :click
          end
        end
      end

      renders_many :items,
                   doc: "The dock's contents, in order: with_card (src:, label:, class: for the card's column, " \
                        "and the open icon as the block) and with_divider (a rule that drags up and down).",
                   types: {
                     card: {
                       renders: lambda { |src:, label:, **attrs, &block|
                         entries << { src: src, label: label, attrs: attrs, icon: block }
                         nil
                       },
                       as: :card
                     },
                     divider: {
                       renders: lambda { |**attrs|
                         entries << { divider: true, attrs: attrs }
                         nil
                       },
                       as: :divider
                     }
                   }

      option :label, :string, default: "Dock", doc: "The dock's accessible name."

      part "cult-ui-dock", "The wrapper placing the bar at the bottom centre of its container"
      part "cult-ui-dock-item", "One card's column: the card, and the dot under it while it is open"
      part "cult-ui-dock-card", "The square card button; aria-pressed is true while it is open, " \
                                "and it then bounces and shows its open icon"
      part "cult-ui-dock-inner", "The card's clipped face"
      part "cult-ui-dock-glow", "The blurred copy of the image laid over the face"
      part "cult-ui-dock-image", "The image as a small round chip, hidden while the card is open"
      part "cult-ui-dock-open", "The open icon, shown in place of the image while the card is open"
      part "cult-ui-dock-dot", "The dot under an open card"
      part "cult-ui-dock-rule", "The divider's thin line"

      # Enforces at least one card.
      # @api private
      def before_render
        # items? runs the block, which fills the entries.
        return if items? && entries.any? { !_1[:divider] }

        raise ArgumentError, "CultUiDock requires at least one with_card"
      end

      private

      # The cards and dividers in declaration order.
      def entries
        @entries ||= []
      end

      # The bar: Poetry's dock, swelling 2x within 150px on the original's spring.
      def bar
        Poetry::Motion::Dock::Component.new(label:, magnification: MAGNIFICATION, distance: DISTANCE,
                                            spring: SPRING, class: css(:bar))
      end

      # A divider: Poetry's draggable, up and down only, left where it is dropped.
      def divider(entry)
        Poetry::Motion::Draggable::Component.new(axis: :y, snap_back: false, **entry[:attrs].except(:class),
                                                 role: "separator", "aria-orientation": "vertical",
                                                 class: class_names(css(:divider), entry[:attrs][:class]))
      end

      # A card's column, with the host's class: on it.
      def item_attributes(entry)
        attrs = element_attributes(:item)
        attrs["class"] = css(:item, class: entry[:attrs][:class]) if entry[:attrs][:class]
        attrs
      end

      # The card button, closed as the server renders it.
      def card_attributes(entry)
        element_attributes(:card, { "type" => "button", "aria-label" => entry[:label], "aria-pressed" => "false" })
      end
    end
  end
end

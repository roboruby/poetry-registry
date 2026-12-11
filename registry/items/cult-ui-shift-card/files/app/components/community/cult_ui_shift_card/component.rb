# frozen_string_literal: true

module Community
  module CultUiShiftCard
    # A 300 px card that shifts its content while it is open. At rest it
    # shows the top content, the middle content below it, and the first
    # line of the bottom content peeking in at the foot. Opening it (the
    # pointer resting on it, a tap, or keyboard focus inside it) hides the
    # middle content, shows the top-animate content over the top, and grows
    # the bottom panel from 38 to 194 px after 0.1 s over 0.3 s; leaving
    # puts it all back. An element given the same
    # data-cult-ui-shift-card-layout-id in two slots is one thing in two
    # places: it travels from where it was drawn to its new place and size
    # (0.3 s on the way in, 0.45 s on the way back). The card scales to
    # 1.02 under a hovering pointer and rises into place on load. Under
    # reduced motion every change happens at once.
    #
    # Adapted from cult-ui's shift-card (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Its
    # layoutId is the data-cult-ui-shift-card-layout-id attribute here, and
    # keyboard focus inside the card opens it too, so the bottom panel's
    # controls can be reached without a pointer.
    #
    # @example A heading, a picture that moves to the corner, and actions below
    #   <%= cult_ui_shift_card do |card| %>
    #     <% card.with_top_content do %>
    #       <h3 class="rounded-md bg-accent p-4 text-lg">Screen Capture</h3>
    #     <% end %>
    #     <% card.with_top_animate_content do %>
    #       <%= image_tag "capture.png", width: 78, alt: "Capture",
    #                     class: "absolute top-1.5 right-2 rounded-sm shadow-lg",
    #                     data: { cult_ui_shift_card_layout_id: "capture" } %>
    #     <% end %>
    #     <% card.with_middle_content do %>
    #       <%= image_tag "capture.png", width: 150, alt: "Capture", class: "rounded-lg",
    #                     data: { cult_ui_shift_card_layout_id: "capture" } %>
    #     <% end %>
    #     <% card.with_bottom_content do %>
    #       <div class="flex flex-col gap-2 bg-primary/90 px-4 pt-1.5 pb-6 text-primary-foreground">
    #         <p>Share your work</p>
    #         <%= poetry_button(variant: :secondary) { "Post" } %>
    #       </div>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_shift_card

      CONTROLLER = :"community--cult-ui-shift-card"

      AGENT_RULES = [
        "Fill the four slots: with_top_content (always shown), with_top_animate_content (shown while open, laid " \
        "out against the 46 px header, so absolute positions place it), with_middle_content (shown at rest) and " \
        "with_bottom_content (the panel at the foot: only its first 32 px or so show at rest, all of it while open).",
        "To move an element between the middle and the top, put an element in each slot with the same " \
        "data-cult-ui-shift-card-layout-id; the card animates the one that appears from where the other was drawn.",
        "Give an element in with_top_animate_content the class cult-ui-shift-card-reveal to pop it in once the move " \
        "lands (from 1.6 times its size and a 4 px blur, 0.15 s after 0.35 s).",
        "Shadows that match the card's take shadow-(--cult-ui-shift-card-shadow)."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :enter, on: :mouseenter
            action :leave, on: :mouseleave
            action :tap, on: :click
            action :focused, on: :focusin
            action :blurred, on: :focusout
            action :outside, on: :pointerdown, at: :document
            action :morphed, on: :"turbo:morph-element"
          end
        end
      end

      renders_one :top_content, doc: "Always shown at the top of the card."
      renders_one :top_animate_content, doc: "Shown over the top while the card is open; positioned against the 46 px header."
      renders_one :middle_content, doc: "Shown in the middle while the card is at rest."
      renders_one :bottom_content, doc: "The panel at the foot: its first line peeks in at rest, and it grows to 194 px while open."

      part "cult-ui-shift-card", "The card; data-state is open while the pointer, a tap or keyboard focus holds it",
           states: { "data-state" => { condition: "always", values: %w[closed open] } },
           vars: { "--cult-ui-shift-card-shadow" => "the card's layered shadow, per scheme; content can wear it too" }
      part "cult-ui-shift-card-header", "The 46 px header holding the top content; the top-animate content lays out against it"
      part "cult-ui-shift-card-top", "Wraps the top content and the top-animate content"
      part "cult-ui-shift-card-top-animate", "The top-animate content, hidden at rest"
      part "cult-ui-shift-card-middle", "The middle's place, with 48 px under it"
      part "cult-ui-shift-card-middle-content", "The middle content, hidden while open"
      part "cult-ui-shift-card-panel", "The panel anchored 6 px below the foot: 38 px tall at rest, 194 px while open"
      part "cult-ui-shift-card-bottom", "The bottom content's column"

      def root_attributes
        super("data-state" => "closed")
      end
    end
  end
end

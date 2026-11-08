# frozen_string_literal: true

module Community
  module MagicuiBentoGrid
    # A bento grid: a three-column grid of fixed-height feature cards, each
    # with a background (an illustration, a marquee, a calendar), an icon,
    # a name, a description and a call to action. On hover or keyboard
    # focus inside a card the text lifts, the icon shrinks and, from the lg
    # breakpoint, the call to action slides up from the bottom edge; below
    # lg the call to action sits under the text. Cards span all three
    # columns unless their class: says otherwise (lg:col-span-1, a row
    # span), so the grid stacks on a phone. Reduced motion keeps the hover
    # states and drops the travel.
    #
    # Adapted from Magic UI's bento-grid (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Two features side by side from lg
    #   <%= magicui_bento_grid do |grid| %>
    #     <% grid.with_card(name: "Save your files", icon: :"file-text", href: "/files",
    #                       cta: "Learn more", description: "We save your files as you type.",
    #                       class: "lg:col-span-1") do %>
    #       <div class="absolute inset-0 bg-muted"></div>
    #     <% end %>
    #     <% grid.with_card(name: "Calendar", icon: :calendar, href: "/calendar", cta: "Learn more",
    #                       description: "Use the calendar to filter your files by date.",
    #                       class: "lg:col-span-2") %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_bento_grid

      AGENT_RULES = [
        "Every card spans the grid's three columns; lay them out with each card's class: (lg:col-span-1, " \
        "lg:col-span-2, lg:row-start-1 lg:row-end-3, ...) so a phone still stacks them.",
        "The card's block is its background, drawn behind the text: position it absolute and keep it decorative " \
        "(no controls the reader needs); the text sits on the card's own surface at the bottom.",
        "Rows are 22rem tall by default; class: on the grid (auto-rows-[18rem]) changes it."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { card: "at least one card" }.freeze

      renders_many :cards,
                   doc: "One feature card: name:, description:, icon: (a lucide name), href: and cta: (the " \
                        "link's text), class: for its place in the grid; the block, if any, is its background.",
                   renders: lambda { |name:, description:, icon:, href:, cta:, **attrs, &block|
                     tiles << { name: name, description: description, icon: icon, href: href, cta: cta,
                                attrs: attrs, background: block }
                     nil
                   }

      part "magicui-bento-grid", "The three-column grid with fixed-height rows"
      part "magicui-bento-grid-card", "One card, spanning three columns unless its class: says otherwise"
      part "magicui-bento-grid-card-background", "The card's background block, behind the text"
      part "magicui-bento-grid-card-content", "The icon, name and description, lifted on hover from lg"
      part "magicui-bento-grid-card-name", "The feature's name, a heading"
      part "magicui-bento-grid-card-description", "The feature's description"
      part "magicui-bento-grid-card-cta-inline", "The call to action under the text, below lg"
      part "magicui-bento-grid-card-cta", "The call to action from lg, sliding up from the " \
                                          "bottom edge on hover or focus"
      part "magicui-bento-grid-card-overlay", "The faint wash over the card on hover"

      # Enforces at least one card.
      # @api private
      def before_render
        raise ArgumentError, "MagicuiBentoGrid requires at least one with_card" unless cards?
      end

      private

      # The card definitions in declaration order.
      def tiles
        @tiles ||= []
      end

      # One card's root markup: its classes merged with the caller's, which
      # win on Tailwind conflicts, and any other attributes it was given.
      def card_attributes(tile)
        attrs = tile[:attrs].transform_keys(&:to_s)
        extra = attrs.delete("class")
        element_attributes(:card, attrs.merge("class" => css(:card, class: extra)))
      end

      # The call to action, a Poetry link button with a trailing arrow.
      def cta_button(tile)
        render(Poetry::Ui::Button::Component.new(variant: :link, size: :sm, href: tile[:href],
                                                 class: css(:cta_button))) do |button|
          button.with_trailing { helpers.poetry_icon(name: :"arrow-right", class: css(:cta_icon)) }
          tile[:cta]
        end
      end
    end
  end
end

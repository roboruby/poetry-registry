# frozen_string_literal: true

module Community
  module CultUiBorderBeamCard
    # Style dictionary for the card. The wrapper is the card's width; the
    # beam's layers, colours and motion are in the item's stylesheet, which
    # reads the wrapper's state.
    class Style < Poetry::Core::Style
      base "relative block w-full min-w-0"

      # The card: positioned, so the beam's frame covers its border box.
      element :card, "relative"
      # The denser card.
      element :card_sm, "gap-3 py-3 text-sm *:data-[slot=card-content]:px-3"
      # The body cell takes the card's corners, which the beam's frame
      # takes from it.
      element :content, "rounded-[inherit]"
      # A card with no body: the cell only holds the beam, over the card.
      element :content_bare, "absolute inset-0 p-0"

      # The beam's frame and bloom, placed and painted by the stylesheet.
      element :beam, "pointer-events-none"
      element :bloom, "pointer-events-none"
    end
  end
end

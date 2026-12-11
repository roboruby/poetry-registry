# frozen_string_literal: true

module Community
  module CultUiTextureCard
    # Style dictionary for the card. The root and the three edges inside it
    # are bare one pixel borders, each a pixel tighter in its corner; the
    # inner border holds the block. Every colour, the corner and the two
    # gradients (behind the root when styled, inside the inner border when
    # not) read custom properties from the item's stylesheet.
    class Style < Poetry::Core::Style
      base "rounded-(--cult-ui-texture-card-radius) border border-(--cult-ui-texture-card-edge-0) " \
           "bg-(image:--cult-ui-texture-card-surface)"

      element :edge_1, "rounded-(--cult-ui-texture-card-radius-1) border border-(--cult-ui-texture-card-edge-1)"
      element :edge_2, "rounded-(--cult-ui-texture-card-radius-2) border border-(--cult-ui-texture-card-edge-2)"
      element :edge_3, "rounded-(--cult-ui-texture-card-radius-3) border border-(--cult-ui-texture-card-edge-3)"
      element :inner, "w-full rounded-(--cult-ui-texture-card-radius-4) border border-(--cult-ui-texture-card-edge-4) " \
                      "bg-(image:--cult-ui-texture-card-inner-surface) text-(--cult-ui-texture-card-fg)"

      # The parts the block writes.
      element :header, "first:pt-6 last:pb-6"
      element :title, "pl-2 text-lg leading-tight font-semibold text-(--cult-ui-texture-card-title)"
      element :description, "pl-2 text-sm text-(--cult-ui-texture-card-description)"
      element :body, "px-6 py-4"
      element :footer, "flex items-center justify-between gap-2 px-6 py-4"
      element :separator, "border border-x-transparent border-t-(--cult-ui-texture-card-separator-top) " \
                          "border-b-(--cult-ui-texture-card-separator-bottom)"
    end
  end
end

# frozen_string_literal: true

module Community
  module NeobrutalismImageCard
    # A figure holding a picture at a 4:3 ratio over a ruled caption, in the
    # Neobrutalism look: a 2px ink border, a 5px corner, the page tint behind
    # the caption and a hard 4px shadow. The picture is stretched to its box,
    # as the original does, never cropped.
    #
    # Adapted from Neobrutalism components' image-card (MIT, Copyright (c)
    # 2023 Samuel Breznjak), https://github.com/ekmas/neobrutalism-components.
    #
    # @example A picture with its caption
    #   <%= neobrutalism_image_card(src: image_path("spring.jpg"), caption: "Spring") %>
    class Component < Poetry::Core::Component
      helper :neobrutalism_image_card

      AGENT_RULES = [
        "src: and caption: are both required. alt: defaults to the caption, so pass it only when the picture needs a different description.",
        "The card is 250px wide; pass class: \"w-80\" or similar to change it."
      ].freeze

      option :src, :string, required: true, doc: "The picture's address."
      option :caption, :string, required: true, doc: "The text under the picture."
      option :alt, :string, doc: "The picture's description. Defaults to the caption."

      part "neobrutalism-image-card", "The figure"
      part "neobrutalism-image-card-image", "The picture"
      part "neobrutalism-image-card-caption", "The caption under a 2px rule"

      private

      def image_alt = alt.presence || caption
    end
  end
end

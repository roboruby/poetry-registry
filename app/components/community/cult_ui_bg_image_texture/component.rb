# frozen_string_literal: true

module Community
  module CultUiBgImageTexture
    # A repeating image texture behind its content: the image tiles across
    # the whole box at the given opacity, decorative and out of the
    # accessibility tree, and the content sits above it.
    #
    # Adapted from cult-ui's bg-image-texture (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A card on a paper texture
    #   <%= cult_ui_bg_image_texture(src: image_path("textures/paper.png"), opacity: 0.3, class: "rounded-lg border p-6") do %>
    #     Welcome back.
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_bg_image_texture

      AGENT_RULES = [
        "The texture is decoration: it is hidden from assistive technology and never carries meaning.",
        "src: is a small seamless tile; it repeats in both directions. Keep opacity low enough for the content to stay legible."
      ].freeze

      option :src, :string, required: true, doc: "The texture image URL or asset path; it tiles across the box."
      option :opacity, :float, default: 0.5, doc: "The texture's opacity, from 0 to 1."

      validates :opacity, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

      part "cult-ui-bg-image-texture", "The positioned root that holds the texture and the content"
      part "cult-ui-bg-image-texture-layer", "The decorative texture layer, tiled across the root"
      part "cult-ui-bg-image-texture-content", "The content above the texture"

      # The texture layer's inline style: the image, quoted for CSS (the
      # template escapes it for HTML), and its opacity.
      # @api private
      def layer_style
        %(background-image: url("#{src.to_s.gsub(/["\\\n]/) { "\\#{it}" }}"); opacity: #{opacity})
      end

      private :layer_style
    end
  end
end

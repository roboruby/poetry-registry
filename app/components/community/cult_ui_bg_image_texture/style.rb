# frozen_string_literal: true

module Community
  module CultUiBgImageTexture
    # Style dictionary for the texture: a positioned root, a tiled layer
    # that never takes pointer events, and the content lifted above it.
    class Style < Poetry::Core::Style
      base "relative"

      element :layer, "pointer-events-none absolute inset-0 bg-repeat"
      element :content, "relative"
    end
  end
end

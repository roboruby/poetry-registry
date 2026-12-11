# frozen_string_literal: true

module Community
  module CultUiIllustrationFluidRendering
    # Style dictionary for the illustration: a block-level SVG that never
    # outgrows its container, its text in the theme's sans face.
    class Style < Poetry::Core::Style
      base "block max-w-full font-sans"
    end
  end
end

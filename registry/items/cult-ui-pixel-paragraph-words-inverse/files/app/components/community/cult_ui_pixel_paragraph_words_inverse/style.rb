# frozen_string_literal: true

module Community
  module CultUiPixelParagraphWordsInverse
    # The inverse pixel paragraph has no classes of its own: it takes the type and
    # width its class: gives it. The pixel faces are the item's stylesheet,
    # keyed by the root's data-face.
    class Style < Poetry::Core::Style
      base ""
    end
  end
end

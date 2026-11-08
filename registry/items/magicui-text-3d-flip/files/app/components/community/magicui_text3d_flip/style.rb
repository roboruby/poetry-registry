# frozen_string_literal: true

module Community
  module MagicuiText3dFlip
    # Style dictionary for the flip: a wrapping row of words, each letter a
    # box that keeps its 3D space, with a face at rest and a second face
    # laid over it, both hidden when turned away. The box geometry per
    # direction lives in the item's stylesheet, keyed on data-direction.
    class Style < Poetry::Core::Style
      base "relative flex flex-wrap"

      element :word, "inline-flex"
      element :char, "inline transform-3d"
      element :face, "relative h-[1lh] backface-hidden"
      element :back, "absolute top-0 left-0 h-[1lh] backface-hidden"
      element :space, "whitespace-pre"
    end
  end
end

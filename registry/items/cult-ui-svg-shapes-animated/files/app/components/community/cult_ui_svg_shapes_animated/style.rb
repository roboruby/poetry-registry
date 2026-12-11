# frozen_string_literal: true

module Community
  module CultUiSvgShapesAnimated
    # Style dictionary for the shape: the original's two class sets, one for
    # closed shapes and one for line art (both the foreground colour at 70%, line art
    # unfilled), chosen by the shape's art in the table, and its
    # flips about the centre. max-w-full keeps a sized shape inside its
    # container.
    class Style < Poetry::Core::Style
      CLOSED = "w-full text-foreground/70 stroke-2"
      LINE_ART = "text-foreground/70 w-full fill-none stroke-2"

      base "max-w-full"

      variant :shape, Shapes::TABLE.transform_values { |entry| entry[:art] == :line ? LINE_ART : CLOSED }
      variant :flip, none: "", vertical: "origin-center -scale-y-100", horizontal: "origin-center -scale-x-100",
                     both: "origin-center -scale-x-100 -scale-y-100"
    end
  end
end

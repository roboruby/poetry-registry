# frozen_string_literal: true

module Community
  module CultUiSvgBands
    # Style dictionary for the band: filled with the page's background colour,
    # outlined in the text colour (the outline's width is the viewBox's unit),
    # plus the classes a few bands add (the ornament scale below md, a bottom
    # origin) and the flips about the centre. max-w-full keeps a sized band
    # inside its container.
    class Style < Poetry::Core::Style
      base "w-full max-w-full fill-background text-foreground"

      variant :shape, Shapes::TABLE.transform_values { |entry| entry[:extra].to_s }
      variant :flip, none: "", vertical: "origin-center -scale-y-100", horizontal: "origin-center -scale-x-100",
                     both: "origin-center -scale-x-100 -scale-y-100"
    end
  end
end

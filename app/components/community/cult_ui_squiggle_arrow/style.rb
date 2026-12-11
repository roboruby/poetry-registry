# frozen_string_literal: true

module Community
  module CultUiSquiggleArrow
    # Style dictionary: the arrow draws in the foreground colour unless a
    # text colour class overrides it, and never outgrows its container. The
    # variant and direction change the drawing, not the classes.
    class Style < Poetry::Core::Style
      base "max-w-full text-foreground"

      variant :variant, wavy: "", bouncy: "", smooth: ""
      variant :direction, right: "", left: "", down: "", up: ""
    end
  end
end

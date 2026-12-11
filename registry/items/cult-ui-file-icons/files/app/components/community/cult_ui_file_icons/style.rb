# frozen_string_literal: true

module Community
  module CultUiFileIcons
    # Style dictionary for the icon: it keeps its place in a row and takes
    # the size and colour from the class around it.
    class Style < Poetry::Core::Style
      base "inline-block shrink-0"
    end
  end
end

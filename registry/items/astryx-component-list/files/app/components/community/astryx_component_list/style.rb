# frozen_string_literal: true

module Community
  module AstryxComponentList
    # The class the list's stylesheet reads: the column of rows, the gap or
    # the dividers between them, the edges against the container, the
    # markers and the header are rules on this class and the data
    # attributes beside it.
    class Style < Poetry::Core::Style
      base "astryx-component-list"

      element :wrapper, ""
      element :header, ""
      element :marker, ""
    end
  end
end

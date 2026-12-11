# frozen_string_literal: true

module Community
  module AstryxComponentLayoutContent
    # The region's box: it fills the content area's height and may shrink
    # below its content, so it scrolls. Its padding and overflow follow the
    # regions around it and are the item's stylesheet, in the base layer.
    class Style < Poetry::Core::Style
      base "box-border h-full flex-1 min-h-0"
    end
  end
end

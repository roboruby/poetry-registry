# frozen_string_literal: true

module Community
  module AstryxComponentLayoutPanel
    # The panel's box: a flex item that keeps its width and clips what
    # overflows. Its padding, rule and scroll follow the layout around it
    # and are the item's stylesheet, in the base layer.
    class Style < Poetry::Core::Style
      base "box-border shrink-0"
    end
  end
end

# frozen_string_literal: true

module Community
  module AstryxComponentText
    # The class the item's stylesheet reads. Every look (type, size, colour,
    # weight, display, clamp, wrapping, alignment, Capsize, decoration) is a
    # rule on this class and a data attribute beside it, so another element
    # that carries both takes it too.
    class Style < Poetry::Core::Style
      base "astryx-component-text"
    end
  end
end

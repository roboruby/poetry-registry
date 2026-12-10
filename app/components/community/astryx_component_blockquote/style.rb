# frozen_string_literal: true

module Community
  module AstryxComponentBlockquote
    # The root's look is the item's stylesheet, in the base layer; the cite is
    # a block 8px under the quotation in 12/20 type, upright.
    class Style < Poetry::Core::Style
      CITE = "block mt-2 text-xs/5 not-italic"

      base "astryx-component-blockquote"
    end
  end
end

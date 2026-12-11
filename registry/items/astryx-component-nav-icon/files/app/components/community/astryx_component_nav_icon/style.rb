# frozen_string_literal: true

module Community
  module AstryxComponentNavIcon
    # A 32px round span in the primary fill; its glyph is 16px at stroke 1.5.
    class Style < Poetry::Core::Style
      base "flex size-8 shrink-0 items-center justify-center rounded-full bg-primary text-primary-foreground"

      element :glyph, "size-4 [stroke-width:1.5px]"
    end
  end
end

# frozen_string_literal: true

module Community
  module NeobrutalismImageCard
    # The look itself is the item's stylesheet (the Neobrutalism tokens
    # resolve there); the classes here are the layout.
    class Style < Poetry::Core::Style
      base "neobrutalism-image-card block w-[250px] overflow-hidden"

      element :image, "block aspect-4/3 w-full"
      element :caption, "block"
    end
  end
end

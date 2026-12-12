# frozen_string_literal: true

module Community
  module NeobrutalismMarquee
    # The look is the item's stylesheet (the Neobrutalism tokens resolve
    # there); the classes here are the layout.
    class Style < Poetry::Core::Style
      base "neobrutalism-marquee block w-full min-w-0"
      element :item, "mx-4 whitespace-nowrap"
    end
  end
end

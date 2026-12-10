# frozen_string_literal: true

module Community
  module AstryxComponentInfoTip
    # Style dictionary: the root is an inline box in the icon restyle's
    # scope, the button is round and bare (2px of padding, no fill) in the
    # muted foreground, the foreground on hover, and the bubble wears the
    # tooltip restyle. The colour's easing and the focus ring are in the
    # item's stylesheet.
    class Style < Poetry::Core::Style
      base "astryx-component-icon inline-flex align-middle"

      element :trigger, "relative m-0 inline-flex items-center justify-center rounded-full border-0 bg-transparent p-0.5 " \
                        "align-middle text-muted-foreground cursor-pointer hover:text-foreground"
      element :bubble, "astryx-component-tooltip"
    end
  end
end

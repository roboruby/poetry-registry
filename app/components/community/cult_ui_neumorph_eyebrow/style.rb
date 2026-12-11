# frozen_string_literal: true

module Community
  module CultUiNeumorphEyebrow
    # Style dictionary for the eyebrow: the pill's structure here, its
    # colours and shadow from the intent's custom properties in the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "mb-2 flex h-6 w-fit items-center rounded-full border-[.75px] border-(--cult-ui-neumorph-eyebrow-border) " \
           "bg-(--cult-ui-neumorph-eyebrow-bg) px-2.5 text-xs font-medium text-(--cult-ui-neumorph-eyebrow-fg) " \
           "shadow-(--cult-ui-neumorph-eyebrow-shadow)"

      variant :intent, { default: "", primary: "", secondary: "" }
    end
  end
end

# frozen_string_literal: true

module Community
  module CultUiNeumorphButton
    # Style dictionary for the button, laid over Poetry's. The face, the
    # text, the edge and the glow read the intent's custom properties from
    # the item's stylesheet, in four states: at rest, hovered (where the
    # button is enabled), pressed and disabled. Hover outranks press, as
    # in the original. The sizes are the original's heights, paddings,
    # corners and type as its page draws them: there the base's text-sm
    # and px-4 outrank medium's and large's type and small's padding;
    # medium is upper case. The timing of the colour, shadow and scale
    # changes is in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "flex shrink items-center justify-center gap-2 whitespace-normal font-medium " \
           "transition-[background-color,box-shadow,scale] data-full-width:w-full " \
           "bg-(--cult-ui-neumorph-button-bg) text-(--cult-ui-neumorph-button-fg) shadow-(--cult-ui-neumorph-button-shadow) " \
           "hover:not-disabled:not-aria-disabled:bg-(--cult-ui-neumorph-button-bg-hover) " \
           "hover:not-disabled:not-aria-disabled:shadow-(--cult-ui-neumorph-button-shadow-hover) " \
           "active:translate-y-0 active:bg-(--cult-ui-neumorph-button-bg-active) " \
           "active:shadow-(--cult-ui-neumorph-button-shadow-active) " \
           "disabled:pointer-events-auto disabled:cursor-not-allowed disabled:bg-(--cult-ui-neumorph-button-bg-disabled) " \
           "disabled:shadow-none aria-disabled:cursor-not-allowed aria-disabled:opacity-50 " \
           "aria-disabled:bg-(--cult-ui-neumorph-button-bg-disabled) aria-disabled:shadow-none"

      # Only the secondary intent has a border; the others drop the one
      # some themes give a button.
      variant :intent, {
        default: "border-0",
        primary: "border-0",
        secondary: "border border-(--cult-ui-neumorph-button-border)",
        danger: "border-0"
      }

      variant :size, {
        small: "h-9 rounded-[8px] px-4 py-1 text-xs",
        medium: "h-11 rounded-[9px] px-4 py-2 text-sm uppercase",
        large: "h-14 rounded-[11px] px-6 py-3 text-sm"
      }

      # The label fades to 0.7 while the button is loading.
      element :label, "transition-opacity duration-200 ease-[cubic-bezier(0.42,0,0.58,1)] group-data-loading/button:opacity-70"
    end
  end
end

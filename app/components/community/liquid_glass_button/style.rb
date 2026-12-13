# frozen_string_literal: true

module Community
  module LiquidGlassButton
    # Style dictionary for the glass button, laid over Poetry's (ghost)
    # button. A pill unless the caller's class carries its own rounded-*
    # class (the merge lets it replace rounded-full), semibold, on one
    # line. The four sizes are the original's heights, paddings, type and
    # icon sizes; they override the theme's size rules, and the base
    # undoes what a theme's button rule would change in the glass: upper
    # case and tracking, a nudge down on press, a transition that would
    # lag the scale the glass writes on every frame, and a ring that the
    # glass's ready rule would drop (the focus mark is an outline). Clear
    # glass wears the core's look until the glass draws; tinted glass wears
    # only the caller's bg-* class, which is its tint.
    class Style < Poetry::Core::Style
      base "cursor-pointer rounded-full py-0 font-semibold whitespace-nowrap select-none normal-case tracking-normal " \
           "transition-none active:translate-y-0 [&_svg]:shrink-0 " \
           "focus-visible:ring-0 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-solid " \
           "focus-visible:outline-ring disabled:pointer-events-auto disabled:cursor-not-allowed disabled:opacity-40 " \
           "aria-disabled:cursor-not-allowed aria-disabled:opacity-40"

      variant :material, {
        clear: Community::LiquidGlassLiquidGlass::Component.host_class(material: :clear),
        tinted: ""
      }

      variant :size, {
        sm: "h-8 gap-1.5 px-4 text-[13px] [&_svg]:size-3.5",
        md: "h-10 gap-2 px-5 text-sm [&_svg]:size-4",
        lg: "h-12 gap-2 px-6 text-[15px] [&_svg]:size-[18px]",
        xl: "h-16 gap-2.5 px-8 text-lg [&_svg]:size-5"
      }

      # The label: a flex item of the button (Poetry's label span lays out as its contents).
      element :text, ""
      # An icon, centred on the label's line.
      element :icon, "flex shrink-0 items-center"
    end
  end
end

# frozen_string_literal: true

module Community
  module LiquidGlassActionButton
    # Style dictionary for the glass action button, laid over Poetry's (ghost)
    # button. A pill, semibold, on one line, with room at its end for the
    # arrow's droplet: apart, the body keeps a droplet and a gap free at its
    # end; merged, only the icon's slot. The three sizes are the original's
    # heights, paddings and type. The base undoes what a theme's button rule
    # would change in the glass: upper case and tracking, a nudge down on
    # press, a transition that would lag the glass, and a ring that the
    # glass's ready rule would drop (the focus mark is an outline). Clear
    # glass wears the core's look until the glass draws; tinted glass wears
    # only the caller's bg-* class, which is its tint.
    class Style < Poetry::Core::Style
      EASE = "duration-300 ease-[cubic-bezier(.2,.8,.2,1)] motion-reduce:transition-none"

      base "cursor-pointer gap-0 rounded-full py-0 font-semibold whitespace-nowrap select-none normal-case tracking-normal " \
           "transition-none active:translate-y-0 [&_svg]:shrink-0 " \
           "focus-visible:ring-0 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-solid " \
           "focus-visible:outline-ring disabled:pointer-events-auto disabled:cursor-not-allowed disabled:opacity-40 " \
           "aria-disabled:cursor-default"

      variant :material, {
        clear: Community::LiquidGlassLiquidGlass::Component.host_class(material: :clear),
        tinted: ""
      }

      variant :size, {
        sm: "h-8 pr-[30px] pl-4 text-[13px]",
        md: "h-10 pr-9 pl-5 text-sm",
        lg: "h-12 pr-[42px] pl-6 text-[15px]"
      }

      # The label's box: 16px larger than the text on every side and faded out over its outer
      # 8px (the item's stylesheet), so a letter's blur has room; its width follows the text.
      element :label, "relative -m-4 box-content inline-flex overflow-hidden p-4 transition-[width] #{EASE} " \
                      "[scale:var(--liquid-glass-bend,1)]"
      # Holds the label unclipped, to measure it.
      element :sizer, "invisible absolute"
      # The words, which change letter by letter.
      element :words, ""
      # Room for the droplet while it is apart; it closes as the droplet melts in.
      element :spacer, "w-0 shrink-0 transition-[width] #{EASE}"
      element :spacer_sm, "in-data-[state=idle]:w-[22px]"
      element :spacer_md, "in-data-[state=idle]:w-[29px]"
      element :spacer_lg, "in-data-[state=idle]:w-9"
      # The divider of the plain CSS look; hidden once the glass draws the droplet.
      element :fallback, "pointer-events-none absolute inset-y-2 w-px bg-current opacity-20 in-data-[state=pending]:hidden in-data-[state=success]:hidden"
      element :fallback_sm, "right-8"
      element :fallback_md, "right-10"
      element :fallback_lg, "right-12"
      # The droplet's place, as tall as the button, at its end; merged it slides in by 3px.
      element :drop, "pointer-events-none absolute top-0 right-0 flex items-center justify-center transition-[translate] " \
                     "[scale:var(--liquid-glass-bend,1)] in-data-[state=pending]:-translate-x-[3px] " \
                     "in-data-[state=success]:-translate-x-[3px] [&_svg]:shrink-0 #{EASE}"
      element :drop_sm, "size-8 [&_svg]:size-3.5"
      element :drop_md, "size-10 [&_svg]:size-4"
      element :drop_lg, "size-12 [&_svg]:size-[18px]"
      # What the droplet shows: the icon, the spinner or the check.
      element :glyph, "flex"
      element :announcer, "sr-only"
    end
  end
end

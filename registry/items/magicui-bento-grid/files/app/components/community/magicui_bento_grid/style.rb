# frozen_string_literal: true

module Community
  module MagicuiBentoGrid
    # Style dictionary for the bento grid. The original's layered shadows
    # and dark inset glow are kept, drawn in the foreground token instead of
    # black and white, so they follow the theme. Hover states also answer
    # focus inside the card. Each class stays one literal, so Tailwind's
    # scan finds it whole.
    class Style < Poetry::Core::Style
      SHADOW = "[box-shadow:0_0_0_1px_color-mix(in_oklab,var(--foreground)_3%,transparent),0_2px_4px_color-mix(in_oklab,var(--foreground)_5%,transparent),0_12px_24px_color-mix(in_oklab,var(--foreground)_5%,transparent)]"
      DARK_SHADOW = "dark:[box-shadow:0_-20px_80px_-20px_color-mix(in_oklab,var(--foreground)_12%,transparent)_inset] dark:border dark:border-foreground/10"
      MOTION = "transition-all duration-300 motion-reduce:transition-none"

      base "grid w-full auto-rows-[22rem] grid-cols-3 gap-4"

      element :card, "group relative col-span-3 flex flex-col justify-between overflow-hidden rounded-xl " \
                     "bg-background transform-gpu #{SHADOW} #{DARK_SHADOW}"
      element :card_background, ""
      element :card_body, "p-4"
      element :card_content, "pointer-events-none z-10 flex transform-gpu flex-col gap-1 #{MOTION} " \
                        "lg:group-hover:-translate-y-10 lg:group-focus-within:-translate-y-10"
      element :card_icon, "size-12 origin-left transform-gpu text-foreground/80 #{MOTION} ease-in-out " \
                     "group-hover:scale-75 group-focus-within:scale-75"
      element :card_name, "text-xl font-semibold text-foreground/80"
      element :card_description, "max-w-lg text-muted-foreground"
      element :card_cta_inline, "pointer-events-none flex w-full flex-row items-center lg:hidden"
      element :card_cta, "pointer-events-none absolute bottom-0 hidden w-full translate-y-10 transform-gpu flex-row " \
                    "items-center p-4 opacity-0 #{MOTION} group-hover:translate-y-0 group-hover:opacity-100 " \
                    "group-focus-within:translate-y-0 group-focus-within:opacity-100 lg:flex"
      # The original passes p-0, but its small button's has-[>svg]:px-2.5
      # survives the merge (the link holds the arrow), so 10 px stay on
      # each side.
      element :cta_button, "pointer-events-auto px-2.5 py-0"
      element :cta_icon, "ms-2 size-4 rtl:rotate-180"
      element :card_overlay, "pointer-events-none absolute inset-0 transform-gpu #{MOTION} " \
                        "group-hover:bg-foreground/[.03] dark:group-hover:bg-muted/10"
    end
  end
end

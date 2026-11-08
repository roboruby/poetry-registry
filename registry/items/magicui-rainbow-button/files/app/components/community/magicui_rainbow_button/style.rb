# frozen_string_literal: true

module Community
  module MagicuiRainbowButton
    # Style dictionary for the button. Three background layers paint it:
    # the face, clipped to the padding box; a fade from the face to clear,
    # over the border box; and the rainbow under both, so it shows through
    # the transparent bottom border and the fade. ::before is the blurred
    # glow under the button. Both rainbows run on the item's keyframe.
    class Style < Poetry::Core::Style
      base "relative inline-flex shrink-0 cursor-pointer items-center justify-center gap-2 whitespace-nowrap rounded-sm " \
           "text-sm font-medium outline-none transition-all focus-visible:ring-[3px] focus-visible:ring-ring/50 " \
           "bg-size-[200%] [background-origin:border-box] [background-clip:padding-box,border-box,border-box] " \
           "animate-[community-magicui-rainbow-button-rainbow_var(--speed,2s)_infinite_linear] " \
           "before:absolute before:bottom-[-20%] before:left-1/2 before:z-0 before:h-1/5 before:w-3/5 before:-translate-x-1/2 " \
           "before:bg-size-[200%] before:bg-(image:--community-magicui-rainbow-button-colors) before:blur-[0.75rem] " \
           "before:animate-[community-magicui-rainbow-button-rainbow_var(--speed,2s)_infinite_linear] " \
           "disabled:pointer-events-none disabled:opacity-50 aria-disabled:pointer-events-none aria-disabled:opacity-50 " \
           "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4"

      variant :variant, {
        default: "border-2 border-transparent text-primary-foreground " \
                 "bg-[linear-gradient(var(--primary),var(--primary)),linear-gradient(var(--primary)_50%,color-mix(in_oklab,var(--primary)_60%,transparent)_80%,transparent),var(--community-magicui-rainbow-button-colors)]",
        outline: "border border-input border-b-transparent text-accent-foreground " \
                 "bg-[linear-gradient(var(--background),var(--background)),linear-gradient(var(--background)_50%,color-mix(in_oklab,var(--foreground)_60%,transparent)_80%,transparent),var(--community-magicui-rainbow-button-colors)]"
      }

      variant :size, {
        default: "h-9 px-4 py-2",
        sm: "h-8 rounded-xl px-3 text-xs",
        lg: "h-11 rounded-xl px-8",
        icon: "size-9"
      }
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiShinyButton
    # Style dictionary for the button: a bordered face with a backdrop blur,
    # the sweep and pop-in keyframes from the item's stylesheet, and a press
    # that sinks the button. Motion stops under reduced motion. No dark-mode
    # glow and no disabled dimming: the original's page draws neither (its
    # glow is written in a form the browser drops, and it adds no disabled
    # style), so a disabled button looks like the others.
    class Style < Poetry::Core::Style
      base "relative cursor-pointer rounded-lg border px-6 py-2 font-medium backdrop-blur-xl " \
           "transition-[box-shadow,scale] duration-300 ease-in-out hover:shadow active:scale-95 " \
           "animate-[community-magicui-shiny-button-sweep_4.3s_linear_infinite,community-magicui-shiny-button-pop_0.7s_ease-out_backwards] " \
           "motion-reduce:animate-none " \
           "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"

      element :label, "relative block size-full text-sm tracking-wide text-foreground/65 uppercase dark:font-light dark:text-foreground/90"
    end
  end
end

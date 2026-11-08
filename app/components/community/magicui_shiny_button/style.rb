# frozen_string_literal: true

module Community
  module MagicuiShinyButton
    # Style dictionary for the button: a bordered face with a backdrop blur,
    # a dark-mode glow from the top, the sweep and pop-in keyframes from the
    # item's stylesheet, and a press that sinks the button. Motion stops
    # under reduced motion.
    class Style < Poetry::Core::Style
      base "relative cursor-pointer rounded-lg border px-6 py-2 font-medium backdrop-blur-xl " \
           "transition-[box-shadow,scale] duration-300 ease-in-out hover:shadow active:scale-95 " \
           "dark:bg-[radial-gradient(circle_at_50%_0%,color-mix(in_oklab,var(--primary)_10%,transparent)_0%,transparent_60%)] " \
           "dark:hover:shadow-[0_0_20px_color-mix(in_oklab,var(--primary)_10%,transparent)] " \
           "animate-[community-magicui-shiny-button-sweep_3.4s_linear_infinite,community-magicui-shiny-button-pop_0.7s_ease-out_backwards] " \
           "motion-reduce:animate-none " \
           "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring disabled:pointer-events-none disabled:opacity-50"

      element :label, "relative block size-full text-sm tracking-wide text-foreground/65 uppercase dark:font-light dark:text-foreground/90"
      element :outline, "pointer-events-none absolute inset-0 z-10 block rounded-[inherit] p-px"
    end
  end
end

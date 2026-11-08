# frozen_string_literal: true

module Community
  module MotionPrimitivesToolbarExpandable
    # Style dictionary for the toolbar: a bordered box as wide as its button
    # row, a panel that takes that width without widening it (w-0
    # min-w-full) and eases its height, and ghost icon buttons that hold the
    # accent while their panel shows.
    class Style < Poetry::Core::Style
      base "w-max rounded-xl border bg-background text-foreground"

      element :panel, "w-0 min-w-full overflow-hidden opacity-100 " \
                      "transition-[height,opacity] duration-[250ms] ease-[cubic-bezier(0.3,0,0,1)] " \
                      "data-ending-style:opacity-0 motion-reduce:transition-none"
      element :inner, "p-2"
      element :content, "px-2 pt-2 text-sm"
      element :menu, "flex gap-2 p-2"
      element :trigger, "shrink-0 rounded-lg text-muted-foreground hover:text-accent-foreground " \
                        "aria-expanded:bg-accent aria-expanded:text-accent-foreground active:scale-[0.98]"
      element :icon, "size-5"
    end
  end
end

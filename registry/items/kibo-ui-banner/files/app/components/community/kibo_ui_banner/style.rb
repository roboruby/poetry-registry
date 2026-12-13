# frozen_string_literal: true

module Community
  module KiboUiBanner
    # Style dictionary for the banner: the primary colour pair, the round
    # icon chip, and the two buttons made transparent so the banner's colour
    # shows through them.
    class Style < Poetry::Core::Style
      base "flex w-full items-center justify-between gap-2 bg-primary px-4 py-2 text-primary-foreground " \
           "data-inset:rounded-lg"

      element :icon, "rounded-full border border-background/20 bg-background/10 p-1 shadow-sm"
      element :title, "flex-1 text-sm"
      element :button, "shrink-0 bg-transparent hover:bg-background/10 hover:text-background"
    end
  end
end

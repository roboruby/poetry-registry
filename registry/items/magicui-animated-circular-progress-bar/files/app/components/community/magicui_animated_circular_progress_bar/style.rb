# frozen_string_literal: true

module Community
  module MagicuiAnimatedCircularProgressBar
    # Style dictionary for the gauge: a 160px square in semibold display
    # type, the filled arc in the primary color and the rest of the ring a
    # faint foreground, each arc's length easing over a second when it
    # changes, and the number fading in once, centered.
    class Style < Poetry::Core::Style
      base "relative size-40 text-2xl font-semibold"

      element :svg, "size-full"
      element :track, "stroke-foreground/10 transition-[stroke-dasharray] duration-1000 ease-[ease] motion-reduce:transition-none"
      element :indicator, "stroke-primary transition-[stroke-dasharray] duration-1000 ease-[ease] motion-reduce:transition-none"
      element :value, "absolute inset-0 m-auto size-fit animate-in fade-in duration-1000 ease-linear motion-reduce:animate-none"
    end
  end
end

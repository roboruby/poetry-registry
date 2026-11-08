# frozen_string_literal: true

module Community
  module CultUiGradientHeading
    # Style dictionary for the heading: the text span's clipped gradient,
    # one element per tone, size and weight. The tones are the theme's ink
    # at two strengths, and pink its primary colour; the sizes and weights
    # are the original's.
    class Style < Poetry::Core::Style
      element :text, "bg-linear-to-t bg-clip-text pb-3 tracking-tight text-transparent"

      element :variant_default, "from-foreground/80 to-foreground/90 dark:from-foreground/90 dark:to-foreground/90"
      element :variant_pink, "from-primary to-primary/90 dark:from-foreground/90 dark:to-foreground/90"
      element :variant_light, "from-background/90 to-background/80 dark:from-foreground/90 dark:to-foreground/80"
      element :variant_secondary, "from-foreground/55 to-foreground/70 dark:from-foreground/90 dark:to-foreground/90"

      element :size_default, "text-2xl sm:text-3xl lg:text-4xl"
      element :size_xxs, "text-base sm:text-lg lg:text-lg"
      element :size_xs, "text-lg sm:text-xl lg:text-2xl"
      element :size_sm, "text-xl sm:text-2xl lg:text-3xl"
      element :size_md, "text-2xl sm:text-3xl lg:text-4xl"
      element :size_lg, "text-3xl sm:text-4xl lg:text-5xl"
      element :size_xl, "text-4xl sm:text-5xl lg:text-6xl"
      element :size_xll, "text-4xl sm:text-6xl lg:text-[5.4rem] lg:leading-2"
      element :size_xxl, "text-5xl sm:text-6xl lg:text-8xl"
      element :size_xxxl, "text-5xl sm:text-6xl lg:text-9xl"

      element :weight_default, "font-bold"
      element :weight_thin, "font-thin"
      element :weight_base, "font-normal"
      element :weight_semi, "font-semibold"
      element :weight_bold, "font-bold"
      element :weight_black, "font-black"
    end
  end
end

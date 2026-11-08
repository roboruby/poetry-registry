# frozen_string_literal: true

module Community
  module ManifestHero
    # Style dictionary for the hero card.
    class Style < Poetry::Core::Style
      base "block w-full min-w-0 rounded-xl border bg-card text-card-foreground shadow-sm"

      element :inner, "flex flex-col items-center justify-center px-6 py-16 sm:px-8 sm:py-20 lg:px-12 lg:py-24"
      element :logos, "mb-8 flex items-center justify-center gap-3 sm:mb-10 sm:gap-4"
      element :logo_image, "h-16 w-auto object-contain sm:h-20"
      element :logo_light, "h-8 w-auto object-contain sm:h-10 dark:hidden"
      element :logo_dark, "hidden h-8 w-auto object-contain sm:h-10 dark:block"
      element :logo_text, "flex size-16 items-center justify-center rounded-xl border bg-background p-3 sm:size-20"
      element :logo_label, "text-xl font-bold tracking-tight text-foreground sm:text-2xl"
      element :separator, "text-lg font-medium text-muted-foreground sm:text-xl"
      element :title, "mb-4 max-w-4xl text-center text-3xl font-bold text-foreground sm:mb-6 sm:text-4xl lg:text-5xl"
      element :subtitle, "mb-8 max-w-2xl text-center text-base text-muted-foreground sm:mb-10 sm:text-lg"
      element :buttons, "flex flex-col items-center justify-center gap-3 sm:flex-row sm:gap-4"
      element :button, "min-w-[140px]"
      element :tech, "mt-12 flex w-full max-w-2xl flex-col items-center border-t pt-8 sm:mt-16 sm:pt-10"
      element :tech_label, "mb-4 text-sm text-muted-foreground"
      element :tech_row, "flex flex-wrap items-center justify-center gap-4"
      element :tech_item, "flex size-12 items-center justify-center rounded-lg border bg-background p-2 sm:size-14"
      element :tech_image, "max-h-full max-w-full object-contain opacity-60 grayscale"
    end
  end
end

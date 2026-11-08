# frozen_string_literal: true

module Community
  module ManifestEventDetail
    # Style dictionary for the event detail: the original's spacing, a
    # 4:3 carousel with round overlay buttons, muted panels and pill tags.
    class Style < Poetry::Core::Style
      base "mx-auto w-full min-w-0 max-w-lg bg-background text-foreground"

      element :carousel, "relative aspect-[4/3] overflow-hidden bg-muted"
      element :image, "h-full w-full object-cover"
      element :dark_button, "rounded-full bg-black/50 text-white hover:bg-black/70 hover:text-white"
      element :light_button, "rounded-full bg-white/90 text-black shadow-sm hover:bg-white hover:text-black"
      element :save_icon, "size-5 group-data-[saved=true]/save:fill-current group-data-[saved=true]/save:text-destructive"
      element :counter, "absolute right-3 bottom-3 rounded-full bg-black/60 px-2.5 py-1 text-xs text-white"

      element :body, "space-y-6 p-4"
      element :pill, "rounded-full border px-3 py-1 text-sm"
      element :category, "inline-block rounded-full bg-muted px-3 py-1 text-sm font-medium"
      element :heading, "text-lg font-semibold"
      element :panel, "rounded-lg bg-muted/50 p-3"
      element :marker, "flex flex-col items-center"
      element :marker_label, "whitespace-nowrap rounded-lg bg-primary px-2.5 py-1.5 text-xs font-semibold text-primary-foreground shadow-md"
      element :marker_tip, "-mt-px size-0 border-x-8 border-t-8 border-x-transparent border-t-primary"
      element :travel, "h-auto w-full justify-start gap-3 rounded-lg p-2 font-normal"
    end
  end
end

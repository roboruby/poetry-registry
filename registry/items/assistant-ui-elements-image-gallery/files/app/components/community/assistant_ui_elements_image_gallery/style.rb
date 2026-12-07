# frozen_string_literal: true

module Community
  module AssistantUiElementsImageGallery
    # The original's classes over the shared surfaces. A failed image flips
    # data-failed on its thumbnail or slide, and group-data swaps the image
    # for the image-off icon.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "@container w-full max-w-md"

      element :grid, "grid grid-cols-2 gap-2 @sm:grid-cols-3"
      element :thumb, "#{S::FIELD} group relative aspect-square overflow-hidden rounded-xl outline-none " \
                      "transition-[transform,background-color] duration-150 hover:scale-[1.01] active:scale-[0.98] " \
                      "focus-visible:ring-1 focus-visible:ring-foreground/30 motion-reduce:transition-none"
      element :thumb_image, "size-full object-cover group-data-[failed]:hidden"
      element :thumb_failed, "hidden size-full items-center justify-center text-muted-foreground group-data-[failed]:flex"
      element :thumb_failed_icon, "size-6 shrink-0"
      element :overflow, "absolute inset-0 flex items-center justify-center bg-foreground/65 text-lg font-medium text-background"

      element :dialog, "community-assistant-ui-elements-image-gallery-dialog gap-3 bg-background p-3 outline-none duration-150 " \
                       "motion-reduce:animate-none sm:max-w-[min(56rem,calc(100%-2rem))]"
      element :stage, "flex min-h-0 items-center justify-center px-10"
      element :slide, "group contents"
      element :slide_image, "max-h-[75vh] max-w-full object-contain group-data-[failed]:hidden"
      element :slide_failed, "hidden h-[min(75vh,32rem)] w-full items-center justify-center text-muted-foreground " \
                             "group-data-[failed]:flex"
      element :slide_failed_icon, "size-8 shrink-0"
      element :row, "flex min-w-0 items-center gap-2"
      element :step, "#{S::GHOST_BUTTON} size-8 shrink-0 disabled:pointer-events-none disabled:opacity-30"
      element :step_icon, "size-4 shrink-0"
      element :info, "flex min-w-0 flex-1 items-center gap-2 text-sm"
      element :info_item, "contents"
      element :caption, "truncate text-foreground/75"
      element :source_link, "flex min-w-0 items-center gap-1 truncate text-muted-foreground transition-colors hover:text-foreground/80"
      element :source_label, "truncate"
      element :source_icon, "size-3 shrink-0"
      element :source_text, "truncate text-muted-foreground"
      element :counter, "#{S::MONO} shrink-0 text-muted-foreground"
    end
  end
end

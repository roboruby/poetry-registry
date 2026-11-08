# frozen_string_literal: true

module Community
  module AssistantUiImage
    # Style dictionary for the image part: a rounded clipped root in three
    # treatments and four widths, a preview whose loading placeholder and
    # error panel follow its data-state, a full-screen zoom layer, and
    # quiet filename, source and action rows below.
    class Style < Poetry::Core::Style
      base "relative overflow-hidden rounded-lg"

      variant :variant, outline: "border border-border", ghost: "bg-transparent", muted: "bg-muted/50"
      variant :size, sm: "max-w-64", default: "max-w-96", lg: "max-w-[512px]", full: "w-full"

      element :trigger, "block cursor-zoom-in outline-none focus-visible:ring-[3px] focus-visible:ring-inset focus-visible:ring-ring/50"
      element :preview, "group/preview relative"
      element :ratio_auto, "min-h-32"
      element :ratio_square, "aspect-square"
      element :ratio_four_three, "aspect-[4/3]"
      element :ratio_video, "aspect-video"
      element :ratio_portrait, "aspect-[9/16]"
      element :loading, "absolute inset-0 flex items-center justify-center bg-muted/50 group-data-[state=loaded]/preview:hidden " \
                        "group-data-[state=error]/preview:hidden"
      element :loading_icon, "size-8 animate-pulse text-muted-foreground motion-reduce:animate-none"
      element :image_auto, "relative block h-auto w-full object-contain group-data-[state=error]/preview:hidden"
      element :image_cover, "relative block h-full w-full object-cover group-data-[state=error]/preview:hidden"
      element :image_contain, "relative block h-full w-full object-contain group-data-[state=error]/preview:hidden"
      element :error, "hidden min-h-32 items-center justify-center bg-muted/50 p-4 group-data-[state=error]/preview:flex"
      element :error_fixed, "absolute inset-0 hidden min-h-32 items-center justify-center bg-muted/50 p-4 group-data-[state=error]/preview:flex"
      element :muted_icon, "size-8 text-muted-foreground"
      element :zoom, "fixed inset-0 m-0 size-full max-h-none max-w-none items-center justify-center border-0 bg-black/80 p-0 " \
                     "open:flex backdrop:bg-transparent"
      element :zoom_image, "max-h-[90%] max-w-[90%] cursor-zoom-out object-contain"
      element :close, "absolute end-4 top-4 rounded-md bg-background/80 p-2 text-muted-foreground outline-none hover:text-foreground " \
                      "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :close_icon, "size-5"
      element :filename, "block truncate px-2 py-1.5 text-xs text-muted-foreground"
      element :generating, "flex min-h-32 items-center justify-center bg-muted/50 p-4"
      element :spinner, "size-8 animate-spin text-muted-foreground motion-reduce:animate-none"
      element :sr_only, "sr-only"
      element :filtered, "flex min-h-32 flex-col items-center justify-center gap-2 bg-muted/50 p-4 text-center"
      element :filtered_title, "text-sm font-medium"
      element :filtered_reason, "text-xs text-muted-foreground"
      element :source, "group/source flex items-center gap-2 border-t px-2 py-1.5 text-xs text-muted-foreground"
      element :source_icon, "size-4 shrink-0 rounded-sm group-data-[icon-failed]/source:hidden"
      element :source_fallback, "flex size-4 shrink-0 items-center justify-center rounded-sm bg-muted text-[10px] font-medium"
      element :source_fallback_standby, "hidden size-4 shrink-0 items-center justify-center rounded-sm bg-muted text-[10px] font-medium " \
                                        "group-data-[icon-failed]/source:flex"
      element :source_link, "truncate hover:text-foreground"
      element :source_label, "truncate"
      element :actions, "flex items-center gap-1 p-1"
      element :action, "inline-flex size-7 items-center justify-center rounded outline-none hover:bg-muted disabled:opacity-50 " \
                       "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :action_icon, "size-4"
      element :regenerate, "group/regenerate contents"
      element :regenerate_icon, "size-4 group-aria-busy/regenerate:animate-spin motion-reduce:animate-none"
    end
  end
end

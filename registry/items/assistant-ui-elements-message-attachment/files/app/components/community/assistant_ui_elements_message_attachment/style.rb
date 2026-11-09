# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageAttachment
    # The original's stack and tile classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-1.5"

      element :image_tile, "group flex w-full items-center gap-3 overflow-hidden rounded-2xl p-2 text-start"
      element :file_tile, "flex w-full items-center gap-2.5 rounded-2xl px-3 py-2.5 text-start transition-colors duration-300"
      element :thumb, "size-12 shrink-0 rounded-xl bg-foreground object-cover transition-transform duration-300 motion-reduce:transition-none"
      element :image_text, "flex min-w-0 flex-1 flex-col gap-0.5 pe-2"
      element :file_text, "flex min-w-0 flex-1 flex-col gap-0.5"
      element :name, "text-foreground/90 truncate text-[13.5px]"
      element :icon_box, "bg-background/70 text-muted-foreground flex size-8 shrink-0 items-center justify-center rounded-lg"
    end
  end
end

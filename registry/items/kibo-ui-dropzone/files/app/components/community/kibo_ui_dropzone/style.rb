# frozen_string_literal: true

module Community
  module KiboUiDropzone
    # The dropzone's classes. The surface's go to the composed outline
    # Button and win over the theme's button size: full width, as tall as
    # its content, a column with 32px of padding, clipping a preview image
    # to its corners, and a 1px ring while files are dragged over it. The
    # title and the names take the button's own type; the lines under them
    # are small and muted, and wrap where the button would not.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :surface, "relative h-auto w-full flex-col overflow-hidden p-8 " \
                        "data-dragging:outline-none data-dragging:ring-1 data-dragging:ring-ring"
      element :empty, "flex flex-col items-center justify-center"
      element :empty_custom, "contents"
      element :badge, "flex size-8 items-center justify-center rounded-md bg-muted text-muted-foreground"
      element :icon, "size-4"
      element :title, "my-2 w-full truncate text-wrap"
      element :prompt, "w-full truncate text-wrap text-xs text-muted-foreground"
      element :caption, "text-wrap text-xs text-muted-foreground"
      element :content, "flex flex-col items-center justify-center"
      element :names, "my-2 w-full truncate"
      element :replace, "w-full text-wrap text-xs text-muted-foreground"
      element :preview, "h-[102px] w-full"
      element :image, "absolute inset-0 size-full object-cover"
    end
  end
end

# frozen_string_literal: true

module Community
  module CultUiMorphSurface
    # Style dictionary for the morph surface. Layout, tokens and type are
    # classes here; the sizes, the corners, the springs, the shadows, the
    # form's fade and the check's entrance are in the item's stylesheet,
    # which reads the root's data-open and data-success. The state classes
    # below key on the same attributes through the root's named group.
    class Style < Poetry::Core::Style
      base "group/cult-ui-morph-surface flex items-end justify-center"

      # The surface: the card's fill (muted in dark), lifted 32 px off the
      # root's foot so it grows upward. Closed, the whole bar opens it.
      element :panel, "relative bottom-8 z-10 flex flex-col items-center overflow-hidden bg-card dark:bg-muted " \
                      "group-data-[open=false]/cult-ui-morph-surface:cursor-pointer " \
                      "group-data-[open=false]/cult-ui-morph-surface:hover:brightness-105"

      # The bar: 44 px at the surface's foot, under the form while open.
      element :dock, "mt-auto flex h-11 shrink-0 items-center justify-center whitespace-nowrap select-none"
      element :row, "flex items-center justify-center gap-6 px-3"
      element :brand, "flex w-fit items-center gap-2"
      element :dot, "flex size-5 shrink-0 items-center justify-center rounded-full bg-primary " \
                    "group-data-[open=true]/cult-ui-morph-surface:opacity-0"
      element :check, "block size-4 text-primary-foreground"
      element :title, "text-sm text-foreground"
      element :trigger, "-m-2 flex flex-1 cursor-pointer justify-end gap-1 rounded-full p-2 text-muted-foreground " \
                        "transition-colors duration-200 hover:text-foreground focus-visible:outline-none " \
                        "focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 " \
                        "focus-visible:ring-offset-card dark:focus-visible:ring-offset-muted"
      element :trigger_icon, "flex items-center"
      element :trigger_label, "ml-1 max-w-[20ch] truncate"

      # The form: the open size at the surface's foot, clipped while the
      # surface is smaller. Closed, it lets clicks through to the bar.
      element :form, "absolute bottom-0 group-data-[open=false]/cult-ui-morph-surface:pointer-events-none"
      element :content, "flex h-full flex-col p-1"
      element :header, "flex justify-between py-1"
      element :label, "z-2 ml-[25px] flex items-center gap-1.5 text-sm text-muted-foreground select-none"
      element :submit, "mt-1 flex -translate-y-[3px] cursor-pointer items-center justify-center gap-1 rounded-xl " \
                       "bg-transparent pr-1 text-center text-sm text-muted-foreground select-none " \
                       "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
      element :kbd, "flex h-6 w-6 items-center justify-center rounded border bg-muted px-1.5 font-sans text-xs text-muted-foreground"
      element :kbd_wide, "flex h-6 w-fit items-center justify-center rounded border bg-muted px-1.5 font-sans text-xs " \
                         "text-muted-foreground"
      element :field, "h-full w-full resize-none scroll-py-2 rounded-t-xs rounded-b-lg bg-muted p-4 text-base " \
                      "text-foreground caret-primary outline-none placeholder:text-muted-foreground " \
                      "focus-visible:ring-1 focus-visible:ring-ring/20 focus-visible:ring-offset-0 dark:bg-accent"
      # The form's dot, where the bar's travels to; shown only while open.
      element :form_dot, "pointer-events-none absolute top-[18.5px] left-4 size-2 rounded-full bg-primary " \
                         "group-data-[open=false]/cult-ui-morph-surface:invisible"
    end
  end
end

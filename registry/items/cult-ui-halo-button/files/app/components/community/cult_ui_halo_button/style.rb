# frozen_string_literal: true

module Community
  module CultUiHaloButton
    # Style dictionary for the button. The layout, the token borders and the
    # type are classes here; the rim's colours, its travel, the fills and
    # the shadow values are in the item's stylesheet, which reads the state
    # from the wrapper (the button hovered or focused, translucent:,
    # loading:). A shadow class here names a custom property that
    # stylesheet sets for light and dark.
    class Style < Poetry::Core::Style
      base "relative inline-flex max-w-full"

      # The 1px pill frame the rim shows through, around the button.
      element :frame, "relative rounded-full p-px"

      # The rim: three blurred blobs in the frame's bottom half, clipped to
      # the pill. Colour, place and travel come from the stylesheet.
      element :rim, "pointer-events-none absolute inset-0 overflow-hidden rounded-full"
      element :glow, "absolute inset-x-0 bottom-0 h-1/2"
      element :blob_primary, "absolute -bottom-4 h-16 w-48 blur-xl"
      element :blob_secondary, "absolute -bottom-3 h-12 w-32 blur-lg"
      element :blob_tertiary, "absolute -bottom-2 h-10 w-24 blur-lg"

      # The face: Poetry's button, its theme's look outranked by these
      # utilities. A disabled face fades and takes no pointer.
      element :button_face, "relative flex h-auto min-h-11 min-w-0 select-none items-center justify-center gap-2.5 rounded-full px-6 py-2.5 " \
                            "border border-border/90 dark:border-border font-medium text-foreground text-sm tracking-tight antialiased " \
                            "shadow-(--cult-ui-halo-button-shadow) outline-none " \
                            "transition-[transform,background-color,backdrop-filter,border-color,box-shadow] duration-200 ease-out " \
                            "hover:border-ring/50 hover:shadow-(--cult-ui-halo-button-shadow-lit) dark:hover:border-ring/60 " \
                            "focus-visible:border-ring/70 focus-visible:ring-2 focus-visible:ring-ring/30 dark:focus-visible:border-ring/45 " \
                            "enabled:active:scale-[0.96] motion-reduce:enabled:active:scale-100 " \
                            "disabled:pointer-events-none disabled:opacity-50"
      element :button_face_translucent, "backdrop-blur-xl backdrop-saturate-150"

      element :label, "flex min-w-0 flex-1 items-center justify-center gap-2"
      element :letters, "inline-flex items-center font-medium text-foreground text-sm tracking-tight antialiased"
      element :letter, "inline-block whitespace-pre"
      element :text, "font-medium text-foreground text-sm tracking-tight antialiased"

      # The slot after the label while loading: a round disc with the spinner.
      element :trailing, "relative size-7 shrink-0"
      element :spinner, "pointer-events-none absolute inset-0 flex items-center justify-center rounded-full " \
                        "bg-muted text-muted-foreground shadow-sm shadow-foreground/10 ring-1 ring-foreground/10"
      element :spinner_icon, "inline-flex origin-center text-muted-foreground animate-spin"
      element :spinner_svg, "h-3.5 w-3.5"
      element :spinner_track, "opacity-[0.22]"
    end
  end
end

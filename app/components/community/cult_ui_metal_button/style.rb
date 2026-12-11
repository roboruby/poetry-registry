# frozen_string_literal: true

module Community
  module CultUiMetalButton
    # Style dictionary for the metal button. The wrapper shrinks to the
    # button. The button keeps its variant's fill as the face (the
    # original's surfaces), loses its border and shadow (the ring and the
    # edge take their place) and keeps its focus ring. The layers sit inside
    # it, under its content, in the original's order: the ring, the circle's
    # hairline, the sheen, the glow and the edge. Their colours, the glow's
    # blend and the fade in once the ring is drawn are in the item's
    # stylesheet, keyed on the wrapper's data-theme and data-metal-variant.
    class Style < Poetry::Core::Style
      base "group/cult-ui-metal-button relative inline-flex w-fit min-w-0 flex-col items-stretch overflow-visible leading-none"

      # The button: a stacking context of its own, so the layers sit over
      # its fill and under its content; the label span passes the corners on.
      element :button, "relative isolate overflow-visible border-0 shadow-none [&>[data-slot=label]]:rounded-[inherit]"
      # An icon-only button keeps its icon on one line, centred.
      element :button_icon, "leading-none [&_svg]:block [&_svg]:shrink-0"
      # The circle variant is fully round.
      element :button_circle, "rounded-full"

      # The faces, one per variant, over Poetry's own.
      element :surface_default, "bg-primary text-primary-foreground transition-colors hover:bg-primary/80"
      element :surface_outline, "bg-background text-foreground transition-colors hover:bg-input/50 dark:bg-input/30"
      element :surface_secondary, "bg-secondary text-secondary-foreground transition-colors hover:bg-secondary/80"
      element :surface_ghost, "bg-transparent text-foreground transition-colors hover:bg-muted/50 dark:hover:bg-muted/50"
      element :surface_destructive, "bg-destructive/10 text-destructive transition-colors hover:bg-destructive/20 " \
                                    "dark:bg-destructive/20 dark:hover:bg-destructive/30"
      element :surface_link, "bg-transparent text-primary transition-colors"

      # The layers, back to front, none taking a pointer.
      element :ring, "pointer-events-none absolute inset-0 -z-5 block size-full rounded-[inherit]"
      element :inner, "pointer-events-none absolute inset-0 -z-4 rounded-[inherit]"
      element :sheen, "pointer-events-none absolute inset-0 -z-3 rounded-[inherit]"
      element :glow, "pointer-events-none absolute inset-0 -z-2"
      element :glow_canvas, "pointer-events-none absolute top-0 left-0 block"
      element :edge, "pointer-events-none absolute inset-0 -z-1 rounded-[inherit]"
    end
  end
end

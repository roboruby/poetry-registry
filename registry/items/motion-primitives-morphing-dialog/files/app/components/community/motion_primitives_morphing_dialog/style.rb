# frozen_string_literal: true

module Community
  module MotionPrimitivesMorphingDialog
    # Style dictionary for the morphing dialog: a root with no box, a card
    # trigger (the original demo's bordered card, 270 px at most) that hides
    # in place while the dialog is open, a <dialog> that fills the viewport
    # and centers the panel over the original's 40% backdrop with a light
    # blur, a bordered panel 500 px wide from sm, and the original's 24 px X
    # in the top right corner. The backdrop fades in; reduced motion stops it.
    class Style < Poetry::Core::Style
      base "contents"

      element :trigger, "relative flex max-w-[270px] cursor-pointer flex-col overflow-hidden rounded-xl border " \
                        "bg-card text-left text-card-foreground outline-none focus-visible:ring-[3px] " \
                        "focus-visible:ring-ring/50 data-open:invisible"
      # open:flex, never a bare display class: that would beat the UA's
      # dialog:not([open]) { display: none } and show the closed dialog.
      element :content, "fixed inset-0 z-50 m-0 size-full max-h-none max-w-none items-center justify-center " \
                        "overflow-visible border-0 bg-transparent p-4 text-inherit open:flex " \
                        "backdrop:bg-background/40 backdrop:backdrop-blur-xs " \
                        "backdrop:animate-[community-motion-primitives-morphing-dialog-fade_0.2s_ease-out] " \
                        "motion-reduce:backdrop:animate-none"
      element :panel, "pointer-events-auto relative flex h-auto max-h-full w-full flex-col overflow-y-auto " \
                      "rounded-3xl border bg-card text-card-foreground sm:w-[500px]"
      element :close, "absolute top-6 right-6 cursor-pointer rounded-full text-current outline-none " \
                      "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :close_icon, "size-6"
    end
  end
end

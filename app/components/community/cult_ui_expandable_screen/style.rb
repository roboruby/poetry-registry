# frozen_string_literal: true

module Community
  module CultUiExpandableScreen
    # Style dictionary for the expandable screen: an inline-block root like
    # the original's trigger wrapper, the trigger fading to 80% while the
    # screen is open (back after a 200 ms delay), a <dialog> that fills the
    # viewport with the original's 12 px (8 px from sm) frame and no
    # backdrop, a scrolling primary panel, the content fading in 150 ms
    # after the panel starts to grow, and a round close button in the
    # panel's text color. Reduced motion stops the fades.
    class Style < Poetry::Core::Style
      base "relative inline-block"

      element :trigger, "relative flex transition-[opacity,scale] delay-200 duration-300 ease-out " \
                        "data-open:scale-80 data-open:opacity-0 data-open:delay-0 motion-reduce:transition-none"
      # open:flex, never a bare display class: that would beat the UA's
      # dialog:not([open]) { display: none } and show the closed dialog.
      element :content, "fixed inset-0 z-50 m-0 size-full max-h-none max-w-none items-center justify-center " \
                        "overflow-visible border-0 bg-transparent p-3 text-inherit backdrop:bg-transparent open:flex sm:p-2"
      element :panel, "relative flex size-full overflow-y-auto bg-primary text-primary-foreground outline-none"
      element :body, "relative z-20 w-full motion-reduce:animate-none " \
                     "animate-[community-cult-ui-expandable-screen-fade-in_0.4s_ease-out_0.15s_backwards]"
      element :close, "absolute top-6 right-6 z-30 flex size-10 cursor-pointer items-center justify-center rounded-full " \
                      "bg-transparent text-current transition-colors hover:bg-current/10"
      element :close_icon, "size-5"
    end
  end
end

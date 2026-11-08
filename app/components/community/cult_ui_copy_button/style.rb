# frozen_string_literal: true

module Community
  module CultUiCopyButton
    # Style dictionary for the copy button: a press that shrinks it a touch,
    # a hit area 8px wider than the button, and the two stacked glyphs that
    # trade places off the root's data-copied, scaling from a quarter size
    # through a 4px blur on a 300ms critically damped spring curve. Reduced
    # motion swaps them at once.
    class Style < Poetry::Core::Style
      # The swap's shared transition: motion's bounce-0, 0.3s spring sampled
      # into linear().
      SWAP = "absolute inset-0 flex items-center justify-center transition-[opacity,scale,filter] duration-300 " \
             "ease-[linear(0,0.079_5%,0.236_10%,0.403_15%,0.551_20%,0.764_30%,0.883_40%,0.945_50%,0.974_60%,0.995_80%,1)] " \
             "motion-reduce:transition-none"

      base "group/cult-ui-copy-button touch-manipulation before:absolute before:-inset-2 before:z-[-1] before:content-[''] " \
           "motion-safe:active:scale-[0.96]"

      variant :layout, {
        inline: "relative shrink-0 overflow-hidden rounded-xl",
        overlay: "absolute top-3 right-2 z-10 size-7 shrink-0 overflow-hidden bg-background focus-visible:opacity-100 " \
                 "[@media(hover:hover)]:hover:opacity-100"
      }

      element :status, "sr-only"
      element :icons, "relative inline-flex size-4 items-center justify-center"
      element :copy, "#{SWAP} group-data-[copied=true]/cult-ui-copy-button:scale-25 " \
                     "group-data-[copied=true]/cult-ui-copy-button:opacity-0 group-data-[copied=true]/cult-ui-copy-button:blur-[4px]"
      element :check, "#{SWAP} scale-25 opacity-0 blur-[4px] group-data-[copied=true]/cult-ui-copy-button:scale-100 " \
                      "group-data-[copied=true]/cult-ui-copy-button:opacity-100 group-data-[copied=true]/cult-ui-copy-button:blur-[0px]"
      element :glyph, "size-4"
    end
  end
end

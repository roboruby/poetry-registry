# frozen_string_literal: true

module Community
  module CultUiSecurityCheckpoint
    # Style dictionary for the checkpoint: the original's 444 by 200 box, two
    # layers of 2px rows 18px apart behind a 300px card. The lines' gradients,
    # the red dots and the card's shadow are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative grid h-[200px] w-full max-w-[444px] min-w-0 grid-cols-[minmax(0,1fr)] place-items-center overflow-hidden rounded-xl bg-muted dark:bg-background"

      element :layer, "absolute inset-0 z-0 flex flex-col items-stretch justify-center gap-[18px]"
      element :row, "relative h-0.5"
      element :blue_fill, "h-0.5 w-full rounded-[1px]"
      element :red_fill, "h-0.5 w-[calc(50%-150px)] rounded-[1px]"
      element :glow, "absolute top-1/2 left-[calc(50%-162px)] size-6 -translate-y-1/2 rounded-full"
      element :dot, "absolute top-1/2 left-[calc(50%-157px)] size-[7px] -translate-y-1/2 rounded-full"
      element :card, "relative z-[1] flex w-[300px] max-w-full flex-col gap-3 rounded-[14px] border bg-card px-5 py-4"
      element :header, "flex items-center gap-2"
      element :heading, "flex flex-1 items-center gap-2"
      element :accent, "h-5 w-[3px] rounded-[2px]"
      element :title, "text-sm leading-5 tracking-[-0.01em] text-foreground"
      element :title_name, "font-semibold"
      element :subtitle, "font-normal"
      element :dots, "flex items-center gap-[3px]"
      element :dot_strong, "size-[5px] rounded-full bg-foreground"
      element :dot_medium, "size-[5px] rounded-full bg-muted-foreground"
      element :dot_faint, "size-[5px] rounded-full bg-muted-foreground/40"
      element :message, "border-l pl-3.5 text-[13px] leading-[19px] tracking-[-0.005em] text-muted-foreground"
    end
  end
end

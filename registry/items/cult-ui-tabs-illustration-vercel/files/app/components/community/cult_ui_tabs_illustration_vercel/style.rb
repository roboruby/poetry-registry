# frozen_string_literal: true

module Community
  module CultUiTabsIllustrationVercel
    # The section's classes: a container in its own light grey, its halves
    # stacked below 48rem and side by side from there with a line between,
    # the heading and the feature buttons on the left, the shown panel at
    # the foot of the right half. A panel is the model's mark in a tile and
    # a bubble with a tail; inside it the streamed reply, the globe over
    # its bar, or the bars over the clock. The reply's 16:9 box is 4:3 in
    # a section narrower than 28rem, so a phone shows a few of its lines.
    # Colours are theme tokens; the states, the motion, the mask and the
    # badge's blue live in the item's stylesheet, keyed on data-state.
    class Style < Poetry::Core::Style
      base "@container w-full min-w-0 overflow-hidden bg-(--cult-ui-tabs-illustration-vercel-bg) font-sans"

      element :layout, "flex flex-col @3xl:min-h-[380px] @3xl:flex-row"
      element :intro, "flex min-w-0 flex-col justify-center px-6 py-8 @3xl:flex-1 @3xl:px-10 @3xl:py-12"
      element :title, "m-0 mb-9 text-2xl leading-[1.2] font-bold tracking-[-0.03em] text-foreground"
      element :features, "flex flex-col"
      element :feature, "flex flex-col items-start"
      element :tab, "block w-fit cursor-pointer rounded-sm py-2.5 text-left outline-none select-none " \
                    "[-webkit-tap-highlight-color:transparent] focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :tab_row, "flex items-center gap-2"
      element :tab_title, "text-base font-semibold tracking-[-0.01em]"
      element :badge, "text-xs font-medium"
      element :track, "mt-1 block h-0.5 overflow-hidden rounded-full"
      element :drain, "block h-full rounded-full bg-foreground"
      element :description, "grid"
      element :description_body, "min-h-0 overflow-hidden"
      element :description_text, "m-0 mb-4 max-w-[400px] text-[15px] leading-[1.6] text-muted-foreground"
      element :divider, "h-px shrink-0 self-stretch bg-border @3xl:h-auto @3xl:w-px"
      element :stage, "flex min-w-0 flex-col items-start justify-end p-6 @3xl:flex-1 @3xl:p-10"
      element :panel, "w-full"
      element :shell, "flex w-full items-end gap-3"
      element :avatar, "flex size-8 shrink-0 items-center justify-center rounded-[8px] bg-card text-foreground " \
                       "shadow-(--cult-ui-tabs-illustration-vercel-shadow)"
      element :avatar_icon, "block"
      element :bubble, "relative min-w-0 flex-1"
      element :surface, "overflow-hidden rounded-[24px] bg-card shadow-(--cult-ui-tabs-illustration-vercel-shadow)"
      element :tail, "absolute -bottom-0.5 -left-[7px] block"
      element :reply_frame, "flex aspect-[4/3] items-start p-4 @md:aspect-video @md:p-5"
      element :reply_box, "relative size-full max-h-[240px] flex-1 overflow-hidden"
      element :reply, "m-0 text-[15px] leading-[1.65] text-muted-foreground"
      element :words, "sr-only"
      element :stream, ""
      element :caret, "ml-px inline-block h-[15px] w-0.5 bg-muted-foreground align-text-bottom"
      element :canvas, "relative aspect-video overflow-hidden bg-card"
      element :globe, "block size-full overflow-visible"
      element :progress, "px-3 pb-2.5"
      element :progress_track, "h-1 overflow-hidden rounded-full bg-border"
      element :progress_fill, "h-full rounded-full bg-primary"
      element :screen, "relative flex aspect-video items-center justify-center overflow-hidden bg-card"
      element :wave, "block h-auto max-w-full"
      element :bar, ""
      element :timeline, "absolute inset-x-3 bottom-2.5 flex items-center gap-2"
      element :clock, "font-mono text-[11px] text-foreground/60 tabular-nums"
      element :timeline_track, "h-[3px] flex-1 overflow-hidden rounded-full bg-foreground/12"
      element :elapsed, "h-full w-0 rounded-full bg-foreground/50"
      element :length, "font-mono text-[11px] text-foreground/40 tabular-nums"
    end
  end
end

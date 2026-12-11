# frozen_string_literal: true

module Community
  module CultUiTweetGrid
    # Style dictionary for the grid: the CSS-columns root with one class per
    # column count, the cell with one per spacing, and the placeholder card.
    class Style < Poetry::Core::Style
      base "max-w-4xl px-2 md:max-w-6xl data-[columns=1]:columns-1 data-[columns=2]:sm:columns-2 data-[columns=3]:md:columns-3 data-[columns=4]:lg:columns-4 data-[columns=5]:xl:columns-5"

      element :item, "break-inside-avoid"
      element :spacing_sm, "mb-2"
      element :spacing_md, "mb-4"
      element :spacing_lg, "mb-6"

      element :card, "rounded-lg border bg-card p-4 text-card-foreground shadow-sm"
      element :header, "mb-3 flex items-center gap-3"
      # The avatar keeps the original's blue (Tailwind blue-500).
      element :avatar, "flex size-10 shrink-0 items-center justify-center rounded-full bg-[oklch(0.623_0.214_259.815)]"
      element :initial, "text-sm font-bold text-white"
      element :name, "font-semibold text-foreground"
      element :handle, "text-sm text-muted-foreground"
      element :text, "mb-3 text-foreground wrap-anywhere"
      element :counts, "flex items-center gap-4 text-sm text-muted-foreground"
    end
  end
end

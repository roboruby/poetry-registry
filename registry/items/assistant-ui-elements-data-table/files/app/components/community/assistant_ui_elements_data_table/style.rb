# frozen_string_literal: true

module Community
  module AssistantUiElementsDataTable
    # The original's paper container, table, header, cells, card list,
    # badges and list chips. Its emerald, amber and red tones are the
    # theme's success, warning and destructive tokens.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      base "#{SURFACES::PAPER} @container w-full overflow-hidden rounded-2xl"

      element :table, "hidden w-full border-collapse @md:table"
      element :head, "border-foreground/10 border-b"
      element :header, "text-muted-foreground px-4 py-3 font-medium"
      element :sort, "focus-visible:ring-foreground/20 -mx-1 rounded px-1 outline-none focus-visible:ring-1"
      element :row, "hover:bg-foreground/[0.025] transition-colors motion-reduce:transition-none"
      element :cell, "text-foreground/80 px-4 py-2.5 align-top text-[13px] leading-5"
      element :cell_end, "text-end tabular-nums"
      element :empty_cell, "text-muted-foreground px-4 py-6 text-center text-[13px]"
      element :list, "space-y-2 p-2.5 @md:hidden"
      element :empty_card, "text-muted-foreground px-2 py-3 text-center text-[13px]"
      element :card, "bg-foreground/[0.025] hover:bg-foreground/[0.04] rounded-xl px-3 py-2 transition-colors motion-reduce:transition-none"
      element :primary, "text-foreground/90 text-[13px] leading-5 font-medium"
      element :fields, "mt-1.5 grid grid-cols-1 gap-x-4 gap-y-1 text-[12px] leading-4 @xs:grid-cols-2"
      element :field, "flex min-w-0 items-baseline justify-between gap-2"
      element :term, "text-muted-foreground truncate"
      element :detail, "text-foreground/75 shrink-0 text-end tabular-nums"
      element :badge, "inline-flex rounded-full px-2 py-0.5 text-xs font-medium"
      element :badge_neutral, "#{SURFACES::FIELD} text-foreground/60"
      element :badge_success, "bg-success/12 text-success"
      element :badge_warning, "bg-warning/12 text-warning"
      element :badge_danger, "bg-destructive/12 text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive"
      element :chip, "#{SURFACES::FIELD} text-foreground/60 rounded-md px-1.5 py-0.5 text-xs"
      element :more, "text-muted-foreground px-1.5 py-0.5 text-xs"
    end
  end
end

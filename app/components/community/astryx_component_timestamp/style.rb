# frozen_string_literal: true

module Community
  module AstryxComponentTimestamp
    # The timestamp's root is the Text item's span, so its type and colour
    # are the Text item's rules. The hover card's root takes no box, its
    # panel wears the hover card and button restyles, and the card's rows
    # are a grid: an optional label column (supporting, secondary), the
    # values (body, primary) and a copy column, 16px apart, 8px between rows.
    class Style < Poetry::Core::Style
      # The card's columns, by which of them it has.
      GRID = {
        "label-value-action" => "grid-cols-[auto_1fr_auto]",
        "label-value" => "grid-cols-[auto_1fr]",
        "value-action" => "grid-cols-[1fr_auto]",
        "value" => "grid-cols-1"
      }.freeze

      base "astryx-component-timestamp"

      element :hover_card, "contents"
      element :panel, "astryx-component-hover-card astryx-component-button"
      element :card, "block"
      element :rows, "m-0 grid items-center gap-x-4 gap-y-2 p-0"
      element :label, "m-0 p-0 whitespace-nowrap text-xs/5 font-normal text-muted-foreground"
      element :value, "m-0 p-0 whitespace-nowrap text-sm/5 font-normal text-foreground"
      element :value_cells, "col-span-2 grid grid-cols-subgrid items-center"
      element :action, "flex items-center justify-end"
      element :copy, "astryx-component-timestamp-copy-button"
      element :glyph, "size-4 stroke-[1.5px]"
      element :status, "sr-only"
      element :link, "astryx-component-timestamp-link"
    end
  end
end

# frozen_string_literal: true

module Community
  module CreativeTimSoftwarePurchaseCard
    # Style dictionary for the purchase card: Poetry's card at the
    # original's width, its header holding the title and the badge on one
    # centred row over the original's empty second row, the detail rows
    # with muted icons and labels, and the two buttons sharing the footer.
    class Style < Poetry::Core::Style
      base "w-full min-w-0 max-w-md"

      element :card, "w-full"
      # The badge sits in the card's action cell, moved to the title's row
      # alone and centred on it, as the original's title row holds it; a
      # flex cell keeps the badge off the text baseline, so the row is the
      # badge's height. The empty second row and gap-2 are the original's.
      element :header, "grid-rows-[auto_auto] items-center gap-2 *:data-[slot=card-action]:row-span-1 " \
                       "*:data-[slot=card-action]:row-start-1 *:data-[slot=card-action]:flex " \
                       "*:data-[slot=card-action]:self-center"
      element :content, "flex flex-col gap-4"
      element :row, "flex items-center gap-3 text-sm"
      element :icon, "size-4 shrink-0 text-muted-foreground"
      element :text, "flex flex-col gap-0.5"
      element :label, "text-xs text-muted-foreground"
      element :value, "font-medium"
      element :price, "text-lg font-semibold"
      element :footer, "gap-3"
      element :form, "flex flex-1"
      element :button, "flex-1"
    end
  end
end

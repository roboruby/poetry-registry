# frozen_string_literal: true

module Community
  module ManifestOrderConfirm
    # Style dictionary for the order confirm card.
    class Style < Poetry::Core::Style
      base "contents"

      element :card, "w-full min-w-0 rounded-md bg-card text-card-foreground sm:rounded-lg"
      element :product, "flex items-start gap-3 p-3 sm:gap-4 sm:p-2"
      element :image, "size-12 shrink-0 rounded-sm bg-muted/30 object-contain sm:size-16 sm:rounded-md"
      element :name, "truncate text-sm font-medium sm:text-base"
      element :meta, "text-xs text-muted-foreground sm:text-sm"
      element :delivery, "space-y-3 p-3 sm:flex sm:items-center sm:justify-between sm:space-y-0 sm:py-2 sm:pr-2 sm:pl-4"
      element :info, "min-w-0 space-y-1.5 text-xs text-muted-foreground sm:flex sm:flex-wrap sm:items-center sm:gap-2 sm:space-y-0 sm:text-sm"
    end
  end
end

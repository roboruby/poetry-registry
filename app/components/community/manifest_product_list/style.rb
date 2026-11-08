# frozen_string_literal: true

module Community
  module ManifestProductList
    # Style dictionary for the product list: bordered 12px cards that ring in
    # the foreground colour when chosen, light or dark badges, muted image
    # wells, carousel arrows and dots, and the picker's table and footer.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :list, "w-full space-y-2 p-1 sm:p-0"
      element :row_card, "flex w-full cursor-pointer items-center gap-3 rounded-[12px] border border-border bg-card p-2 text-left transition-all hover:border-foreground/50 " \
                         "data-[selected=true]:border-foreground data-[selected=true]:ring-1 data-[selected=true]:ring-foreground " \
                         "disabled:cursor-not-allowed! disabled:opacity-50"
      element :thumb, "relative size-16 shrink-0 overflow-hidden rounded-md bg-muted/30"
      element :image, "h-full w-full object-contain"
      element :placeholder, "h-full w-full bg-muted"
      element :badge_sm, "absolute top-1 left-1 rounded border border-border bg-background px-1 py-0.5 text-[8px] font-medium text-foreground " \
                         "data-[discount=true]:border-transparent data-[discount=true]:bg-foreground data-[discount=true]:text-background"
      element :badge, "absolute top-2 left-2 rounded border border-border bg-background px-1.5 py-0.5 text-[10px] font-medium text-foreground " \
                      "data-[discount=true]:border-transparent data-[discount=true]:bg-foreground data-[discount=true]:text-background"
      element :body, "min-w-0 flex-1 space-y-0.5"
      element :name, "truncate text-sm font-medium"
      element :description, "truncate text-xs text-muted-foreground"
      element :prices, "flex items-center gap-2"
      element :price, "text-sm font-semibold"
      element :original, "text-xs text-muted-foreground line-through"
      element :chevron, "size-4 shrink-0 text-muted-foreground"

      element :grid_wrap, "w-full p-1 sm:p-0"
      element :grid_4, "grid grid-cols-2 gap-2 sm:grid-cols-4 sm:gap-3"
      element :grid_3, "grid grid-cols-2 gap-2 sm:grid-cols-3 sm:gap-3"
      element :tile, "cursor-pointer overflow-hidden rounded-[12px] border border-border bg-card text-left transition-all hover:border-foreground/50 " \
                     "data-[selected=true]:border-foreground data-[selected=true]:ring-1 data-[selected=true]:ring-foreground " \
                     "disabled:cursor-not-allowed! disabled:opacity-50"
      element :tile_image, "aspect-square w-full bg-muted/30 object-contain lg:aspect-auto lg:h-28"
      element :tile_placeholder, "aspect-square w-full bg-muted lg:aspect-auto lg:h-28"
      element :tile_body, "space-y-0.5 p-2 sm:space-y-1 sm:p-3"
      element :tile_name, "line-clamp-1 text-xs font-medium sm:text-sm"
      element :tile_description, "line-clamp-1 text-[10px] text-muted-foreground sm:text-xs"
      element :tile_foot, "flex items-center justify-between"
      element :tile_prices, "flex items-baseline gap-1"
      element :tile_price, "text-xs font-semibold sm:text-sm"
      element :tile_original, "text-[10px] text-muted-foreground line-through sm:text-xs"
      element :rating, "hidden items-center gap-0.5 text-xs text-muted-foreground sm:flex"
      element :star, "size-3 fill-warning text-warning"
      element :stock, "text-[10px] text-destructive sm:text-xs"

      element :phone, "px-0.5 sm:hidden"
      element :tablet, "hidden px-0.5 sm:block lg:hidden"
      element :motion, "w-full animate-[community-manifest-product-list-in_300ms_ease-out] motion-reduce:animate-none"
      element :pair_grid, "grid grid-cols-2 gap-2 animate-[community-manifest-product-list-in_300ms_ease-out] motion-reduce:animate-none"
      element :slide_card, "hidden w-full cursor-pointer items-center gap-3 rounded-[12px] border border-border bg-card p-2 text-left hover:border-foreground/50 data-[active=true]:flex " \
                           "data-[selected=true]:border-foreground data-[selected=true]:ring-1 data-[selected=true]:ring-foreground " \
                           "disabled:cursor-not-allowed! disabled:opacity-50"
      element :dots, "mt-3 flex justify-center gap-1.5"
      element :dot, "h-1.5 w-1.5 cursor-pointer rounded-full bg-foreground/30 transition-all duration-300 hover:bg-foreground/50 " \
                    "data-[active=true]:w-4 data-[active=true]:bg-foreground motion-reduce:transition-none"
      element :desktop, "relative hidden lg:block"
      element :arrow, "absolute top-1/2 z-10 flex size-8 -translate-y-1/2 cursor-pointer items-center justify-center rounded-full border bg-background/80 shadow-sm backdrop-blur-sm hover:bg-background " \
                      "disabled:pointer-events-none disabled:opacity-0"
      element :arrow_left, "left-2"
      element :arrow_right, "right-2"
      element :viewport, "-mx-1 overflow-hidden py-1"
      element :track, "flex gap-3 px-1 transition-transform duration-300 ease-out motion-reduce:transition-none"
      element :column_card, "w-40 shrink-0 cursor-pointer rounded-[12px] border border-border bg-card text-left hover:border-foreground/50 " \
                            "data-[selected=true]:border-foreground data-[selected=true]:ring-1 data-[selected=true]:ring-foreground " \
                            "disabled:cursor-not-allowed! disabled:opacity-50"
      element :column_media, "relative h-28 w-full overflow-hidden rounded-t-[11px] bg-muted/30"
      element :column_body, "space-y-1 p-3"

      element :picker, "w-full space-y-3 rounded-md p-4 sm:rounded-lg sm:p-0"
      element :pick_cards, "space-y-2 px-0.5 sm:hidden"
      element :pick_card, "group flex w-full cursor-pointer items-center gap-3 rounded-md border border-border bg-card p-2 text-left transition-all hover:border-foreground/30 " \
                          "aria-checked:border-foreground aria-checked:ring-1 aria-checked:ring-foreground disabled:cursor-not-allowed! disabled:opacity-50"
      element :box, "flex size-4 shrink-0 items-center justify-center rounded border border-border text-background transition-colors " \
                    "group-aria-checked:border-foreground group-aria-checked:bg-foreground"
      element :box_button, "group flex size-4 cursor-pointer items-center justify-center rounded border border-border text-background transition-colors hover:border-foreground/50 " \
                           "aria-checked:border-foreground aria-checked:bg-foreground disabled:cursor-not-allowed"
      element :tick, "hidden size-3 group-aria-checked:block"
      element :tick_self, "hidden size-3 group-aria-checked:block"
      element :pick_thumb, "size-12 shrink-0 overflow-hidden rounded bg-muted/30"
      element :pick_end, "shrink-0 text-right"
      element :table_wrap, "mb-0 hidden overflow-x-auto rounded-md sm:block sm:rounded-lg"
      element :table, "w-full text-sm"
      element :thead, "border-b bg-muted/50"
      element :th_box, "w-10 px-3 py-3"
      element :th, "px-3 py-3 text-left font-medium text-muted-foreground"
      element :th_price, "px-3 py-3 text-right font-medium text-muted-foreground"
      element :tr, "cursor-pointer border-b border-border transition-colors last:border-0 hover:bg-muted/30 data-[stock=false]:cursor-not-allowed data-[stock=false]:opacity-50 data-[stock=false]:hover:bg-transparent"
      element :td, "px-3 py-3"
      element :td_price, "px-3 py-3 text-right"
      element :td_product, "flex items-center gap-3"
      element :td_thumb, "size-10 shrink-0 overflow-hidden rounded bg-muted/30"
      element :td_name, "truncate font-medium"
      element :td_stock, "text-xs text-destructive"
      element :td_amount, "font-semibold"
      element :footer, "flex items-center justify-between gap-4 border-t p-3"
      element :summary, "text-xs text-muted-foreground sm:text-sm"
      element :summary_total, "font-medium text-foreground"
      element :cart_icon, "mr-1.5 size-4"
    end
  end
end

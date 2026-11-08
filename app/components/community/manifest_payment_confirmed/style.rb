# frozen_string_literal: true

module Community
  module ManifestPaymentConfirmed
    # Style dictionary for the payment confirmation card.
    class Style < Poetry::Core::Style
      base "contents"

      element :card, "w-full min-w-0 overflow-hidden rounded-lg border bg-card text-card-foreground"
      element :mobile, "sm:hidden"
      element :desktop, "hidden sm:block"
      element :desktop_flex, "hidden items-center gap-3 p-3 sm:flex"
      element :mobile_head, "flex flex-col items-center gap-1 border-b bg-muted px-3 py-3"
      element :mobile_body, "space-y-4 p-4"
      element :mobile_body_lg, "space-y-4 p-4"
      element :mark_sm, "flex size-8 items-center justify-center rounded-full bg-foreground text-background"
      element :mark_xs, "flex size-6 shrink-0 items-center justify-center rounded-full bg-foreground text-background"
      element :mark_md, "flex size-10 items-center justify-center rounded-full bg-foreground text-background"
      element :mark_row, "flex size-9 shrink-0 items-center justify-center rounded-full bg-foreground text-background"
      element :title_sm, "text-sm font-medium"
      element :title_lg, "text-base font-semibold"
      element :order, "text-xs text-muted-foreground"
      element :head_row, "flex items-center gap-2 border-b bg-muted px-4 py-2"
      element :center, "flex justify-center"
      element :thumb, "size-20 shrink-0 overflow-hidden rounded-lg bg-muted"
      element :thumb_sm, "size-9 shrink-0 overflow-hidden rounded-lg bg-muted"
      element :img, "size-full object-cover"
      element :stack, "space-y-1 text-center"
      element :name, "text-base font-medium"
      element :name_sm, "text-sm font-medium"
      element :muted, "text-sm text-muted-foreground"
      element :facts, "flex items-center justify-between border-y py-3"
      element :fact_label, "text-xs text-muted-foreground"
      element :total, "text-lg font-semibold"
      element :fact_value, "text-sm font-medium"
      element :wide, "w-full"
      element :body, "p-4"
      element :product, "flex gap-4"
      element :info, "min-w-0 flex-1"
      element :price_row, "mt-2 flex items-center justify-between"
      element :foot, "mt-4 flex justify-end border-t pt-4"
      element :text_row, "min-w-0 flex-1"
      element :text_line, "flex items-center gap-2"
      element :small, "text-xs text-muted-foreground"
      element :price_sm, "shrink-0 text-right font-semibold"
    end
  end
end

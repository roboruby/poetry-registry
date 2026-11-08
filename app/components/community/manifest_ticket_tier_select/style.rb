# frozen_string_literal: true

module Community
  module ManifestTicketTierSelect
    # Style dictionary for the ticket tier select: a card with the tiers on
    # the left and the order summary on the right (stacked on a phone).
    class Style < Poetry::Core::Style
      base "w-full min-w-0 rounded-xl border bg-card p-6 text-card-foreground"

      element :layout, "flex flex-col gap-6 lg:flex-row"
      element :main, "min-w-0 flex-1"
      element :header, "mb-6 text-center"
      element :title, "text-xl font-semibold"
      element :date, "mt-1 text-sm text-muted-foreground"
      element :tiers, "space-y-4"
      element :tier, "rounded-lg border p-4 transition-colors data-[selected=true]:border-primary data-[selected=true]:ring-1 data-[selected=true]:ring-primary"
      element :tier_head, "flex items-center justify-between gap-3"
      element :tier_name, "font-medium"
      element :stepper, "flex items-center gap-3"
      element :step_button, "size-8 shrink-0 rounded-full disabled:opacity-50"
      element :qty, "w-6 text-center font-medium"
      element :price_row, "mt-3 flex items-baseline gap-2"
      element :price, "font-semibold"
      element :muted, "text-sm text-muted-foreground"
      element :ends, "mt-1 text-sm text-muted-foreground"
      element :description, "mt-3 text-sm text-muted-foreground"
      element :checkout_row, "mt-6"
      element :checkout, "w-full"
      element :side, "w-full shrink-0 lg:w-80"
      element :image, "mb-4 h-40 w-full rounded-lg object-cover"
      element :summary, "rounded-lg border bg-muted/30 p-4"
      element :summary_title, "mb-4 font-semibold"
      element :lines, "space-y-2"
      element :line, "flex justify-between text-sm"
      element :totals, "mt-4 space-y-2 border-t pt-4"
      element :row, "flex justify-between text-sm"
      element :fees_label, "flex items-center gap-1"
      element :grand, "mt-4 border-t pt-4"
      element :grand_row, "flex justify-between font-semibold"
    end
  end
end

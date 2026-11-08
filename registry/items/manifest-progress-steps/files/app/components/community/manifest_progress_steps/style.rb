# frozen_string_literal: true

module Community
  module ManifestProgressSteps
    # Style dictionary for the progress steps: a card whose steps stack on a
    # phone and run in a row from sm up, each marker styled by its status.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 flex-col gap-2 rounded-lg bg-card p-4 sm:flex-row sm:items-center"

      element :step, "flex items-center gap-2"
      element :item, "flex items-center gap-2"
      element :marker, "flex size-5 shrink-0 items-center justify-center rounded-full text-xs " \
                       "data-[status=completed]:bg-foreground data-[status=completed]:text-background " \
                       "data-[status=current]:border-2 data-[status=current]:border-foreground " \
                       "data-[status=pending]:border data-[status=pending]:border-muted-foreground/40"
      element :label, "text-xs data-[status=current]:font-medium data-[status=pending]:text-muted-foreground sm:text-sm"
      element :rule, "hidden h-px w-4 bg-border sm:block"
    end
  end
end

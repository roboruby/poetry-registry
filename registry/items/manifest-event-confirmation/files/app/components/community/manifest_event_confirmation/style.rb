# frozen_string_literal: true

module Community
  module ManifestEventConfirmation
    # Style dictionary for the event confirmation card.
    class Style < Poetry::Core::Style
      base "contents"

      element :card, "w-full min-w-0 rounded-xl border bg-card p-6 text-card-foreground"
      element :header, "mb-8 flex flex-col items-start justify-between gap-4 sm:flex-row sm:items-center"
      element :title_wrap, "flex items-center gap-3"
      element :badge, "flex size-10 shrink-0 items-center justify-center rounded-full bg-success/10 text-success"
      element :heading, "text-xl font-semibold"
      element :order, "text-sm text-muted-foreground"
      element :details, "mb-8"
      element :label, "text-xs font-semibold uppercase tracking-wider text-muted-foreground"
      element :event, "mb-6 text-2xl font-bold leading-tight"
      element :grid, "grid grid-cols-1 gap-6 sm:grid-cols-3"
      element :value, "text-sm"
      element :organizer, "mb-8 rounded-lg border bg-muted/30 p-4"
      element :organizer_row, "flex items-center justify-between gap-3"
      element :organizer_who, "flex min-w-0 items-center gap-3"
      element :avatar, "size-12 shrink-0 rounded-full object-cover"
      element :initial, "flex size-12 shrink-0 items-center justify-center rounded-full bg-muted text-lg font-semibold text-muted-foreground"
      element :hint, "text-sm text-muted-foreground"
      element :name, "font-semibold"
      element :caption, "text-xs text-muted-foreground"
      element :share, "flex items-center gap-4"
      element :share_button, "rounded-full"
    end
  end
end

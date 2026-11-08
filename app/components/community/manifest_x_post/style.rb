# frozen_string_literal: true

module Community
  module ManifestXPost
    # Style dictionary for the post card.
    class Style < Poetry::Core::Style
      base "block w-full min-w-0"

      element :card, "rounded-xl border bg-card p-4 text-card-foreground"
      element :row, "flex gap-3"
      element :avatar, "flex size-10 shrink-0 items-center justify-center rounded-full bg-foreground text-sm font-semibold text-background"
      element :avatar_image, "size-10 shrink-0 rounded-full object-cover"
      element :body, "min-w-0 flex-1"
      element :header, "flex flex-wrap items-center gap-1"
      element :name, "text-sm font-bold"
      element :badge, "size-4 text-chart-4"
      element :muted, "text-sm text-muted-foreground"
      element :content, "mt-1 text-sm whitespace-pre-wrap"
      element :actions, "mt-3 flex max-w-md items-center justify-between text-muted-foreground"
      element :action, "flex cursor-pointer items-center gap-1.5 text-xs transition-colors"
      element :icon, "size-4"
    end
  end
end

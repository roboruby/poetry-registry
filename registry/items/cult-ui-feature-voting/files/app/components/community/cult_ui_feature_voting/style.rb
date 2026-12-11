# frozen_string_literal: true

module Community
  module CultUiFeatureVoting
    # The list's classes: a column of bordered rows. The upvote layout puts a
    # stacked arrow-and-count button before the words and tints the row while
    # it is voted; the inline layout puts the words first and the count and a
    # "Vote" button at the row's end.
    class Style < Poetry::Core::Style
      base "group/cult-ui-feature-voting flex flex-col gap-2"

      element :item, "border-border flex gap-3 rounded-lg border data-[disabled]:cursor-not-allowed data-[disabled]:opacity-50"
      element :item_upvote, "bg-background data-[voted]:bg-muted items-start p-3"
      element :item_inline, "items-center justify-between p-3"

      element :trigger, "focus-visible:ring-ring rounded-md border focus-visible:ring-2 focus-visible:ring-offset-2 " \
                        "focus-visible:outline-none disabled:pointer-events-none disabled:opacity-50"
      element :trigger_upvote, "border-border bg-background text-muted-foreground hover:bg-muted hover:text-foreground " \
                               "data-[state=voted]:bg-muted data-[state=voted]:text-foreground flex shrink-0 flex-col " \
                               "items-center gap-0.5 px-2 py-1.5"
      element :trigger_inline, "px-2 py-1 text-sm"
      element :arrow, "size-4"

      element :text, "flex min-w-0 flex-col gap-0.5"
      element :title, "text-sm"
      element :title_upvote, "text-foreground font-medium text-balance"
      element :description, "text-muted-foreground"
      element :description_upvote, "text-sm text-pretty"
      element :description_inline, "text-xs"
      element :actions, "flex items-center gap-2"
      element :count_upvote, "text-xs font-medium tabular-nums"
      element :count_inline, "text-sm tabular-nums"
    end
  end
end

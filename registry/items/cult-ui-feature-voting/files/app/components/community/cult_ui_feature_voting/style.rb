# frozen_string_literal: true

module Community
  module CultUiFeatureVoting
    # The list's classes: a column of rows. Each layout carries its own border
    # and radius. The upvote layout puts a stacked arrow-and-count button
    # before the words in a bordered row and tints the row while it is voted;
    # the inline layout puts the words first and the count and a "Vote" button
    # at the row's end; the compact layout is a borderless row with the title
    # and a small arrow-and-count button.
    class Style < Poetry::Core::Style
      base "group/cult-ui-feature-voting flex flex-col gap-2 data-[layout=compact]:gap-1"

      element :item, "flex data-[disabled]:cursor-not-allowed data-[disabled]:opacity-50"
      element :item_upvote, "border-border bg-background data-[voted]:bg-muted items-start gap-3 rounded-lg border p-3"
      element :item_inline, "border-border items-center justify-between gap-3 rounded-lg border p-3"
      element :item_compact, "hover:bg-muted data-[voted]:bg-muted items-center justify-between gap-2 rounded px-2 py-1.5"

      element :trigger, "focus-visible:ring-ring focus-visible:ring-2 focus-visible:ring-offset-2 " \
                        "focus-visible:outline-none disabled:pointer-events-none disabled:opacity-50"
      element :trigger_upvote, "border-border bg-background text-muted-foreground hover:bg-muted hover:text-foreground " \
                               "data-[state=voted]:bg-muted data-[state=voted]:text-foreground flex shrink-0 flex-col " \
                               "items-center gap-0.5 rounded-md border px-2 py-1.5"
      element :trigger_inline, "rounded-md border px-2 py-1 text-sm"
      element :trigger_compact, "text-muted-foreground hover:text-foreground data-[state=voted]:text-foreground " \
                                "data-[state=voted]:font-medium flex items-center gap-1 rounded px-1.5 py-0.5 text-xs"
      element :arrow_upvote, "size-4"
      element :arrow_compact, "size-3"

      element :text, "flex min-w-0 flex-col gap-0.5"
      element :title, "text-sm"
      element :title_upvote, "text-foreground font-medium text-balance"
      element :title_compact, "text-foreground"
      element :description, "text-muted-foreground"
      element :description_upvote, "text-sm text-pretty"
      element :description_inline, "text-xs"
      element :actions, "flex items-center gap-2"
      element :count_upvote, "text-xs font-medium tabular-nums"
      element :count_inline, "text-sm tabular-nums"
      element :count_compact, "tabular-nums"
    end
  end
end

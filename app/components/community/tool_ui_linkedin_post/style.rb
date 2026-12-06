# frozen_string_literal: true

module Community
  module ToolUiLinkedinPost
    # Style dictionary for the post card.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-xl min-w-0 flex-col gap-3"

      element :card, "flex flex-col gap-3 rounded-lg border bg-card p-3 text-card-foreground shadow-sm"
      element :header, "flex items-start gap-3"
      element :avatar, "size-12 shrink-0 rounded-full object-cover"
      element :who, "flex min-w-0 flex-1 flex-col leading-tight"
      element :name, "text-sm font-semibold"
      element :headline, "line-clamp-1 text-xs text-muted-foreground"
      element :when, "mt-0.5 flex items-center gap-1 text-xs text-muted-foreground"
      element :logo, "size-5 shrink-0 text-[#0077b5]"
      element :body, "text-sm leading-relaxed text-pretty wrap-break-word whitespace-pre-wrap"
      element :more, "ml-1 font-medium text-muted-foreground hover:text-foreground hover:underline"
      element :media, "overflow-hidden rounded-lg"
      element :image, "aspect-video w-full object-cover"
      element :video, "aspect-video w-full object-contain"
      element :preview, "block overflow-hidden rounded-lg border"
      element :preview_link, "transition-colors hover:bg-muted/50"
      element :preview_image, "h-40 w-full object-cover"
      element :preview_body, "p-3"
      element :preview_title, "line-clamp-2 font-medium text-pretty"
      element :preview_domain, "mt-1 text-xs text-muted-foreground"
      element :actions, "mt-1 flex items-center gap-1 border-t pt-1.5"
      # The original's small button keeps its has-svg padding (10px) over the
      # px-3 it asks for. A liked Like is blue, label and outline alike; the
      # thumb stays unfilled, as the original's does.
      element :action, "h-auto gap-1.5 px-2.5 py-2 hover:bg-muted aria-pressed:text-info"
      element :action_label, "text-xs font-medium"
    end
  end
end

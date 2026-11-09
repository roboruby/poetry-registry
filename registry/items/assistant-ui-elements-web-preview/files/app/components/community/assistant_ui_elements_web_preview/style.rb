# frozen_string_literal: true

module Community
  module AssistantUiElementsWebPreview
    # The original's paper card, bar, URL pill and body classes. The
    # loading state hangs off the root's data-loading (group-data variants).
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} group/web-preview flex w-full max-w-md flex-col overflow-hidden rounded-2xl"

      element :bar, "flex items-center gap-1.5 px-2.5 py-2"
      element :button, "#{Community::AssistantUiElementsSurfacesHelper::GHOST_BUTTON} size-7 shrink-0"
      element :reload_form, "contents"
      element :icon, "size-3.5 shrink-0"
      element :spin, "group-data-[loading=true]/web-preview:animate-spin motion-reduce:animate-none"
      element :url, "#{Community::AssistantUiElementsSurfacesHelper::FIELD} flex min-w-0 flex-1 items-center gap-1.5 rounded-full px-2.5 py-1"
      element :origin, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground min-w-0 truncate"
      element :body, "border-foreground/[0.07] relative min-h-[9rem] border-t"
      element :content, "transition-opacity duration-300 motion-reduce:transition-none group-data-[loading=true]/web-preview:invisible group-data-[loading=true]/web-preview:opacity-0"
      element :loading, "absolute inset-0 hidden items-center justify-center group-data-[loading=true]/web-preview:flex"
      element :label, "text-muted-foreground relative inline-block text-xs leading-none"
    end
  end
end

# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentCard
    # Style dictionary: the paper card, the icon tile, skill rows with a
    # field-styled name chip, and the Connect / Connected button.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-3.5 rounded-[20px] p-4"

      element :header, "flex items-start gap-3"
      element :icon, "bg-foreground/[0.05] text-muted-foreground flex size-9 shrink-0 items-center justify-center rounded-xl"
      element :titles, "flex min-w-0 flex-1 flex-col"
      element :title_row, "flex items-baseline gap-2"
      element :name, "truncate text-[13.5px] font-medium"
      element :version, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground shrink-0"
      element :provider, "text-muted-foreground truncate text-xs"
      element :description, "text-foreground/60 text-xs leading-relaxed"
      element :skills, "flex flex-col gap-1.5"
      element :skill, "flex items-baseline gap-2"
      element :skill_name, "#{Community::AssistantUiElementsSurfacesHelper::FIELD} #{Community::AssistantUiElementsSurfacesHelper::MONO} " \
                           "text-muted-foreground shrink-0 rounded-md px-1.5 py-0.5"
      element :skill_description, "text-muted-foreground min-w-0 flex-1 truncate text-xs"
      element :footer, "border-foreground/[0.07] flex items-center gap-2 border-t pt-3"
      element :endpoint, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground min-w-0 flex-1 truncate"
      element :model, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground shrink-0"
      element :form, "contents"
element :button, "flex h-8 w-full items-center justify-center gap-1.5 rounded-full px-3.5 text-xs font-medium disabled:pointer-events-none " \
                 "data-[connected=false]:bg-foreground data-[connected=false]:text-background data-[connected=false]:transition-[opacity,scale] " \
                 "data-[connected=false]:duration-150 data-[connected=false]:ease-[cubic-bezier(0.23,1,0.32,1)] data-[connected=false]:hover:opacity-90 " \
                 "data-[connected=false]:active:scale-[0.96] data-[connected=false]:motion-reduce:transition-none data-[connected=false]:forced-colors:border " \
                 "data-[connected=true]:bg-foreground/[0.04] data-[connected=true]:forced-colors:border data-[connected=true]:dark:bg-foreground/[0.06] " \
                 "data-[connected=true]:text-muted-foreground"
    end
  end
end

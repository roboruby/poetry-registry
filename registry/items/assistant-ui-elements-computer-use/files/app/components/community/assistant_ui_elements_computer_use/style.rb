# frozen_string_literal: true

module Community
  module AssistantUiElementsComputerUse
    # Style dictionary: the original's classes, with the surfaces module's
    # PAPER, FIELD and MONO by full name.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper unless const_defined?(:SURFACES, false)

      base "#{SURFACES::PAPER} flex w-full min-w-0 max-w-md flex-col overflow-hidden rounded-2xl"

      element :bar, "flex items-center gap-2 px-3 py-2"
      element :dots, "flex shrink-0 gap-1"
      element :dot, "size-2 rounded-full"
      element :url, "#{SURFACES::FIELD} #{SURFACES::MONO} text-muted-foreground min-w-0 flex-1 truncate rounded-full px-2.5 py-1"
      element :screen, "border-foreground/[0.07] relative min-h-[8.5rem] overflow-hidden border-t"
      element :trail, "pointer-events-none absolute size-2 rounded-full bg-chart-2 transition-opacity duration-300"
      element :cursor, "pointer-events-none absolute size-4 transition-[left,top] duration-500 ease-out motion-reduce:transition-none"
      element :cursor_icon, "size-4 fill-chart-2 text-chart-2"
      element :footer, "border-foreground/[0.07] flex items-center gap-2 border-t px-3.5 py-2"
      element :action, "#{SURFACES::MONO} text-muted-foreground shrink-0"
      element :target, "text-foreground/80 min-w-0 flex-1 truncate text-[13px]"
      element :count, "#{SURFACES::MONO} text-muted-foreground shrink-0 tabular-nums"
    end
  end
end

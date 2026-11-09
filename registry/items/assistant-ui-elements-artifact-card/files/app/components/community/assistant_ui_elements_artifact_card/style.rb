# frozen_string_literal: true

module Community
  module AssistantUiElementsArtifactCard
    # Style dictionary: the paper card, the icon tile, the status and meta lines.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper unless const_defined?(:SURFACES, false)

      base "#{SURFACES::PAPER} group flex w-full max-w-xs items-center gap-3 rounded-[20px] p-3.5 " \
           "transition-transform duration-150 hover:-translate-y-px active:scale-[0.98]"

      element :tile, "bg-foreground/[0.05] text-muted-foreground flex size-9 shrink-0 items-center justify-center rounded-xl"
      element :icon, "size-4"
      element :icon_pulse, "size-4 animate-pulse motion-reduce:animate-none"
      element :status, "#{SURFACES::MONO} text-muted-foreground flex items-center gap-1"
      element :meta, "#{SURFACES::MONO} community-assistant-ui-elements-artifact-card-meta text-muted-foreground"
      element :arrow, "text-foreground/35 size-3.5 opacity-0 transition-opacity group-hover:opacity-100"
    end
  end
end

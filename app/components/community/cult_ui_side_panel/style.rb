# frozen_string_literal: true

module Community
  module CultUiSidePanel
    # Style dictionary for the side panel. Layout, tokens and type are
    # classes here; the open width, the springs, the content's entrance and
    # reduced motion are in the item's stylesheet, which reads the root's
    # data-open.
    class Style < Poetry::Core::Style
      base "group/cult-ui-side-panel flex w-full flex-col items-start"

      # The panel stays dark in both schemes, so it carries dark beside its
      # token classes.
      element :panel, "dark relative w-[160px] overflow-hidden rounded-r-[44px] bg-card text-card-foreground md:w-[260px]"
      element :header, "flex w-full items-center justify-start py-1 pl-4 group-data-[open=true]/cult-ui-side-panel:pr-3 " \
                       "md:py-3 md:pl-4"
      element :content, "grid"
      element :body, "min-h-0 overflow-hidden"
      element :inner, "origin-center"
    end
  end
end

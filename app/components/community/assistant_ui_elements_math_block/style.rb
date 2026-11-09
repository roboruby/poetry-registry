# frozen_string_literal: true

module Community
  module AssistantUiElementsMathBlock
    # The original's card, label, step, expression and note classes; the
    # card wears the surfaces PAPER.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-2.5 rounded-2xl p-4"

      element :label, "text-muted-foreground"
      element :step, "community-assistant-ui-elements-math-block-in flex flex-col gap-1"
      element :expression, "text-foreground/90 overflow-x-auto py-1 text-center font-serif text-[17px] leading-relaxed italic"
      element :note, "text-muted-foreground text-center"
    end
  end
end

# frozen_string_literal: true

module Community
  module AssistantUiElementsVoice
    # Style dictionary for the voice orb: a 64px box (class: resizes it)
    # holding the static CSS orb and, over it, the canvas the shader fills.
    # The orb's colours live in the item's stylesheet, keyed on
    # data-variant and data-state.
    class Style < Poetry::Core::Style
      base "relative inline-block size-16 shrink-0 align-middle"

      element :fallback, "pointer-events-none absolute inset-0"
      element :canvas, "pointer-events-none absolute inset-0 block size-full"
    end
  end
end

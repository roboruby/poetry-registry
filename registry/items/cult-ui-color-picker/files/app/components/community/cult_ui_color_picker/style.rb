# frozen_string_literal: true

module Community
  module CultUiColorPicker
    # Style dictionary: the 200 px outline trigger (swatch, text, chevron
    # at half strength), the 240 px panel padded 12 px, the plane, the hue
    # track, the text field beside its swatch and the six-column presets.
    # The plane's layers, the rainbow, the presets' colours and the hover
    # and press scales are the item's stylesheet.
    class Style < Poetry::Core::Style
      base "inline-flex"

      element :trigger, "w-50 justify-start px-3 text-left font-normal"
      element :trigger_swatch, "mr-2 size-4 shrink-0 rounded-full bg-(--cult-ui-color-picker-color) shadow-sm"
      element :text, "grow"
      element :chevron, "size-4 opacity-50"

      element :panel, "w-60 p-3"
      element :body, "flex flex-col gap-3"
      element :plane, "relative h-40 w-full cursor-crosshair overflow-hidden rounded-lg"
      element :handle, "absolute size-4 rounded-full border-2 border-white shadow-md"
      element :hue, "h-3 w-full cursor-pointer appearance-none rounded-full"
      element :field, "flex items-center gap-2"
      element :label, "sr-only"
      element :input, "h-8 grow px-2 text-sm"
      element :field_swatch, "size-8 rounded-md bg-(--cult-ui-color-picker-color) shadow-sm"
      element :presets, "grid grid-cols-6 gap-2"
      element :preset, "group/preset relative size-8 rounded-full outline-none focus-visible:ring-[3px] " \
                       "focus-visible:ring-ring/50"
      element :check, "absolute inset-0 m-auto hidden size-4 text-white group-aria-pressed/preset:block"
    end
  end
end

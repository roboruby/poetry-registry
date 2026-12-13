# frozen_string_literal: true

module Community
  module LiquidGlassCheckbox
    # Style dictionary for the glass checkbox, as the original lays it out:
    # the box beside a label column, its top on the label's, the label at
    # least as tall as the box so one line sits level with it. Poetry's
    # checkbox takes the box's size and corners (30% of the side, or a
    # circle), its checked fill and check from the root's colour
    # properties, and an outline for its focus ring: once the glass draws,
    # the item's stylesheet clears the box's border, fill, shadow and check,
    # and the canvas over it is the look. The canvas reaches 40% of the box
    # past its left and top edges and 120% below it, for the cap's rim and
    # shadow. A disabled checkbox dims the box, canvas included, to 40%.
    class Style < Poetry::Core::Style
      base "group/liquid-glass-checkbox inline-flex min-w-0 items-start gap-3"

      element :box, "relative inline-flex shrink-0 group-data-disabled/liquid-glass-checkbox:opacity-40"

      # Poetry's checkbox: its own ring and dimming give way to the
      # original's outline and the box's dimming.
      element :control, "cursor-pointer focus-visible:ring-0 focus-visible:outline-2 focus-visible:outline-offset-2 " \
                        "focus-visible:outline-solid focus-visible:outline-ring disabled:cursor-not-allowed " \
                        "disabled:opacity-100 data-checked:border-(--liquid-glass-checkbox-fill) " \
                        "data-checked:bg-(--liquid-glass-checkbox-fill) data-checked:text-(--liquid-glass-checkbox-mark) " \
                        "dark:data-checked:bg-(--liquid-glass-checkbox-fill)"
      element :control_sm, "size-4.5 rounded-[5.4px]"
      element :control_md, "size-5.5 rounded-[6.6px]"
      element :control_lg, "size-7 rounded-[8.4px]"
      element :control_rounded, ""
      element :control_circle, "rounded-full"

      # The canvas: 180 by 260 hundredths of the box, from 40 hundredths
      # above and left of it.
      element :canvas, "pointer-events-none absolute block max-w-none"
      element :canvas_sm, "-top-[7.2px] -left-[7.2px] h-[46.8px] w-[32.4px]"
      element :canvas_md, "-top-[8.8px] -left-[8.8px] h-[57.2px] w-[39.6px]"
      element :canvas_lg, "-top-[11.2px] -left-[11.2px] h-[72.8px] w-[50.4px]"

      element :label, "relative flex min-w-0 cursor-pointer select-none flex-col justify-center " \
                      "group-data-disabled/liquid-glass-checkbox:cursor-not-allowed"
      element :label_sm, "min-h-4.5"
      element :label_md, "min-h-5.5"
      element :label_lg, "min-h-7"
      element :text, "font-medium text-[13px] text-foreground leading-5"
      element :description, "text-[12px] text-muted-foreground"
    end
  end
end

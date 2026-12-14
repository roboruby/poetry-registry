# frozen_string_literal: true

module Community
  module ReuiColorPicker
    # The original's classes. Every colour control is a focusable group
    # with a 16px thumb (white ring, hairline and soft shadow, a 4px ring
    # while its control has keyboard focus) and a 10% foreground hairline
    # inside its edge. The area is 160px tall and full width, its corners
    # the small radius; a track is 12px and round. The fields' widths start
    # at each one's widest value. Swatches are 24px chips in a grid that
    # fills its width, a hover growing one by a tenth. The popover is 288px,
    # 336px with opacity (384px below md). The checkerboard, the empty
    # chip's slash and the area's fades are the item's stylesheet.
    class Style < Poetry::Core::Style
      CONTROL = "group/reui-color-picker-control relative outline-none select-none " \
                "[--reui-color-picker-thumb-size:calc(var(--spacing)*4)] aria-disabled:pointer-events-none " \
                "aria-disabled:opacity-50 data-dragging:cursor-grabbing"
      EDGE = "after:pointer-events-none after:absolute after:inset-0 after:rounded-[inherit] after:inset-ring " \
             "after:inset-ring-foreground/10"
      TRAVEL = "absolute inset-y-0 left-[calc(var(--reui-color-picker-thumb-size)/2)] h-full " \
               "w-[calc(100%-var(--reui-color-picker-thumb-size))] overflow-visible"

      base "group/reui-color-picker min-w-0"

      element :trigger, "font-normal normal-case tracking-normal tabular-nums data-placeholder:text-muted-foreground"
      element :trigger_default, "w-full justify-start"
      element :trigger_custom, ""
      element :trigger_value, "flex-1 text-start"
      element :trigger_chevron, "flex text-muted-foreground"
      element :trigger_popover, "w-full"
      element :trigger_popover_custom, "shrink-0"
      element :input_popover, "flex"
      element :value, "truncate"
      element :swatch, "relative inline-flex size-4 shrink-0 overflow-hidden forced-color-adjust-none #{EDGE}"
      element :swatch_square, "rounded-[4px]"
      element :swatch_circle, "rounded-full"
      element :paint, "pointer-events-none absolute inset-0 size-full"

      element :content, "w-(--reui-color-picker-content-width) max-w-[calc(100vw-1rem)]"
      element :content_narrow, "[--reui-color-picker-content-width:--spacing(72)]"
      element :content_alpha, "[--reui-color-picker-content-width:--spacing(96)] " \
                              "md:[--reui-color-picker-content-width:--spacing(84)]"

      element :panel, "flex w-full min-w-0 flex-col gap-3"
      element :panel_row, "flex items-center gap-3"
      element :panel_sliders, "flex min-w-0 flex-1 flex-col gap-2.5"

      element :area, "#{CONTROL} #{EDGE} h-40 w-full touch-none rounded-sm forced-color-adjust-none"
      element :area_hue, "absolute inset-0 size-full overflow-hidden rounded-[inherit]"
      element :area_shade, "absolute inset-0 rounded-[inherit]"
      element :thumb, "size-(--reui-color-picker-thumb-size) -translate-x-1/2 -translate-y-1/2 rounded-full border-2 " \
                      "border-white shadow-[0_0_0_1px_rgb(0_0_0/0.12),0_1px_3px_rgb(0_0_0/0.3)] ring-ring/50 " \
                      "transition-[box-shadow] group-focus-visible/reui-color-picker-control:ring-4 " \
                      "forced-colors:outline-2 forced-colors:outline-solid"
      element :thumb_area, "pointer-events-none absolute inset-0 size-full overflow-visible"
      element :thumb_track, "pointer-events-none #{TRAVEL}"

      element :slider, "#{CONTROL} #{EDGE} h-3 min-h-3 w-full min-w-0 touch-pan-y rounded-full forced-color-adjust-none"
      element :slider_paint, "absolute inset-0 overflow-hidden rounded-[inherit]"
      element :slider_track, TRAVEL

      element :fields, ""
      element :fields_body, "flex min-w-0 flex-1 self-stretch"
      element :fields_set, "flex min-w-0 flex-1 self-stretch"
      element :format_addon, "-ml-1 pr-1"
      element :format_trigger, "gap-1 text-xs font-medium"
      element :format_content, "w-auto min-w-56"
      element :format_name, "w-12 shrink-0 font-medium"
      element :format_text, "truncate text-xs text-muted-foreground tabular-nums"
      element :channel, "h-auto min-w-0 self-stretch pr-1 pl-2 tabular-nums"
      element :channel_hex, "flex-[1_1_calc(5.8ch+0.75rem)] uppercase"
      element :channel_alpha, "flex-[1_1_calc(4.8ch+0.75rem)]"
      element :channel_short, "flex-[1_1_calc(3.25ch+0.75rem)]"
      element :channel_lightness, "flex-[1_1_calc(3.7ch+0.75rem)]"
      element :channel_wide, "flex-[1_1_calc(4.7ch+0.75rem)]"
      element :alpha_input, "w-[calc(4.8ch+0.75rem)] flex-none"

      element :input_addon, "-ml-1"
      element :input_text, "tabular-nums"

      element :swatches, "group/reui-color-picker-swatches grid grid-cols-[repeat(auto-fill,var(--reui-color-picker-swatch-size))] " \
                         "justify-between gap-x-1 gap-y-1.5 outline-none [--reui-color-picker-swatch-size:calc(var(--spacing)*6)] " \
                         "aria-disabled:opacity-50 data-empty:focus-visible:outline-2 data-empty:focus-visible:outline-offset-2 " \
                         "data-empty:focus-visible:outline-ring"
      element :swatch_item, "group/reui-color-picker-swatch-item relative flex size-(--reui-color-picker-swatch-size) shrink-0 " \
                            "cursor-default items-center justify-center overflow-hidden outline-offset-2 transition-[scale] " \
                            "duration-150 forced-color-adjust-none #{EDGE} not-aria-disabled:hover:scale-110 " \
                            "aria-disabled:opacity-40 motion-reduce:transition-none " \
                            "group-focus-visible/reui-color-picker-swatches:data-active:outline-2 " \
                            "group-focus-visible/reui-color-picker-swatches:data-active:outline-ring"
      element :swatch_item_square, "rounded-sm"
      element :swatch_item_circle, "rounded-full"
      element :check, "relative hidden size-3.5 group-data-selected/reui-color-picker-swatch-item:block"

      element :action, ""
      element :action_icon, ""
      element :copy_icon, "in-data-copied:hidden"
      element :copied_icon, "hidden in-data-copied:block"
      element :status, "sr-only"
    end
  end
end

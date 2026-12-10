# frozen_string_literal: true

module Community
  module CultUiAppleProDisplayXdr
    # Style dictionary for the display: the original's geometry (the 5px
    # aluminium rim, the 11/7/16px bezel, the 10, 8 and 6px corners, the
    # stand at 30% of the width), the dock's spacing and the four built-in
    # screens' layouts. The hardware's colours, the screens' colours, the
    # glow and the dock's swell are in the item's stylesheet, keyed by slot.
    class Style < Poetry::Core::Style
      base "relative isolate flex flex-col items-center"

      element :body, "relative flex w-full flex-col items-center"
      element :shadow, "pointer-events-none absolute top-[6%] left-[5%] -z-10 h-[58%] w-[90%]"
      element :figure, "relative m-0 w-full"
      element :case, "relative w-full pb-1"
      element :frame, "relative box-border w-full rounded-[10px] p-[5px]"
      element :lip, "pointer-events-none absolute inset-[3px] rounded-[8px]"
      element :bezel, "relative w-full overflow-hidden rounded-[8px] px-[7px] pt-[11px] pb-[16px]"
      element :camera, "absolute top-[3px] left-1/2 z-20 flex -translate-x-1/2 items-center gap-[3px]"
      element :lens, "size-[3px] shrink-0 rounded-full"
      element :led, "size-px shrink-0 rounded-full"
      element :screen, "relative aspect-video w-full max-w-full overflow-hidden rounded-[6px] bg-black text-left"
      element :view, "absolute inset-0 z-0 overflow-hidden rounded-[inherit]"
      element :cycle, "absolute inset-0 z-[1] cursor-pointer border-0 bg-transparent p-0 outline-none"
      element :glare, "pointer-events-none absolute inset-0 rounded-[8px] mix-blend-soft-light"
      element :contact, "pointer-events-none absolute bottom-0 left-1/2 z-5 h-[10px] w-[42%] -translate-x-1/2 " \
                        "translate-y-[2px]"

      # The dock: Poetry's dock, placed and spaced as the original's.
      element :dock, "absolute bottom-[5%] left-1/2 z-10 max-w-[98%] -translate-x-1/2 justify-center gap-0 " \
                     "space-x-0.5 rounded-[22px] border-0 bg-transparent px-2.5 pt-1 pb-0 " \
                     "sm:bottom-[5.5%] sm:gap-1.5 sm:px-3"
      element :tile, "mt-1 flex flex-col items-center pb-[9px]"
      element :tile_button, "relative cursor-default border-0 bg-transparent p-0"
      element :face, "flex size-[28px] items-center justify-center overflow-hidden rounded-[9px] sm:size-[26px]"
      element :glyph, "size-4 sm:size-[18px]"
      element :download_glyph, "size-4 text-white/80 sm:size-3.5"
      element :divider, "mx-0.5 h-[22px] w-px shrink-0 bg-black/10"
      element :tip, "cult-ui-apple-pro-display-xdr-tip"
      element :cable_tip, "cult-ui-apple-pro-display-xdr-tip cult-ui-apple-pro-display-xdr-cable-tip"

      # The stand: the hinge seam, the column with its cable opening, and
      # the foot with its two rubber pads.
      element :stand, "relative -mt-px flex w-full flex-col items-center"
      element :hinge, "mb-[2px] h-[2px] w-[min(30%,220px)] rounded-full"
      element :column, "relative flex w-[30%] min-w-[72px] flex-col items-center"
      element :neck, "relative w-full flex-1 overflow-visible rounded-[6px]"
      element :cable, "absolute top-[20%] left-1/2 z-10 h-[20%] min-h-[22px] w-[15%] min-w-[10px] -translate-x-1/2 " \
                      "cursor-default rounded-full border-0 p-0"
      element :foot, "relative h-[9px] w-[52%] shrink-0 rounded-[6px]"
      element :foot_edge, "absolute inset-x-0 top-0 h-px rounded-t-md bg-black/22"
      element :foot_shine, "absolute inset-x-0 top-px h-px rounded-t-md bg-white/18"
      element :foot_pad, "absolute bottom-0 h-[3px] w-[12%] translate-y-[40%] rounded-full opacity-90"

      # The wallpaper screen: the image over the wallpaper's colours.
      element :wallpaper, "absolute inset-0"
      element :wallpaper_image, "absolute inset-0 size-full object-cover"
      element :gradient, "absolute inset-0"

      # The grading screen: a menu bar, the clips, the viewer and its
      # scopes, and the timeline.
      element :grading, "absolute inset-0 flex flex-col"
      element :grading_bar, "flex h-[9%] min-h-[20px] items-center border-b px-[2.5%]"
      element :grading_menu, "flex gap-[1.5%] opacity-80"
      element :grading_menu_item, "text-[5px] sm:text-[6px]"
      element :grading_badges, "ml-auto flex items-center gap-1"
      element :grading_badge, "rounded-sm px-1 py-px text-[4px]"
      element :grading_body, "relative flex flex-1 gap-[1%] p-[1%]"
      element :grading_clips, "flex w-[14%] flex-col gap-px border-r pr-[1%]"
      element :grading_clip, "h-[18%] min-h-[12px] rounded-sm"
      element :grading_viewer, "relative flex min-w-0 flex-1 items-center justify-center overflow-hidden rounded-sm"
      element :grading_image, "absolute inset-[4%] rounded-[2px]"
      element :grading_lines, "absolute inset-0 opacity-25 mix-blend-overlay"
      element :grading_scan, "size-full"
      element :grading_scopes, "flex w-[12%] flex-col gap-px border-l pl-[1%]"
      element :grading_meter, "h-[22%] min-h-[14px] rounded-sm"
      element :grading_wheel, "flex flex-1 flex-col justify-end gap-px pb-[2%]"
      element :grading_scope, "h-[40%] min-h-[24px] rounded-sm opacity-90"
      element :grading_timeline, "flex h-[11%] min-h-[22px] flex-col border-t px-[1.5%] pt-[1%]"
      element :grading_track, "mb-[2px] h-[22%] rounded-sm"
      element :grading_controls, "flex flex-1 items-center gap-[2%]"
      element :grading_key, "size-[8px] rounded-sm"
      element :grading_rule, "h-px flex-1"
      element :grading_dots, "flex gap-1"
      element :grading_dot, "size-[6px] rounded-full"

      # The photo screen: Develop and Library tabs, the panels and the
      # print in the middle.
      element :photo, "absolute inset-0 flex flex-col"
      element :photo_bar, "flex h-[8%] min-h-[18px] items-center border-b px-[2%]"
      element :photo_tab, "text-[5px] sm:text-[6px]"
      element :photo_tab_next, "ml-3 text-[5px] sm:text-[6px]"
      element :photo_body, "relative flex flex-1 overflow-hidden"
      element :photo_presets, "w-[18%] border-r p-[2%]"
      element :photo_preset, "mb-1 h-[14%] rounded-sm last:mb-0"
      element :photo_stage, "relative flex min-w-0 flex-1 items-center justify-center p-[3%]"
      element :photo_print, "aspect-4/3 w-[85%] max-w-full rounded-sm shadow-2xl"
      element :photo_panel, "flex w-[16%] flex-col border-l p-[2%]"
      element :photo_swatch, "mb-2 h-[28%] min-h-[20px] rounded-sm"
      element :photo_slider, "h-[12%] min-h-[10px] rounded-sm"
    end
  end
end

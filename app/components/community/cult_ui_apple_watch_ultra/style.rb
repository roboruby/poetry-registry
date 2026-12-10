# frozen_string_literal: true

module Community
  module CultUiAppleWatchUltra
    # Style dictionary for the watch: the original's geometry (the case's
    # 86px corner, the bezel and screen inset 12 and 4 px inside it, the
    # band 192px wide and 80px past the case, the crown 20px out on the
    # right), the compass ring and the face's type. The hardware's colours,
    # the ring's turn, the flash and the crossfade are in the item's
    # stylesheet, keyed by slot.
    class Style < Poetry::Core::Style
      base "relative shrink-0 px-5 py-20"

      element :body, "relative cursor-pointer select-none"

      # The band's two ends, behind the case: the strap, its stitching and
      # the dark core down the middle.
      element :band_top, "absolute -top-20 left-1/2 z-0 h-24 w-48 -translate-x-1/2"
      element :band_bottom, "absolute -bottom-20 left-1/2 z-0 h-26 w-48 -translate-x-1/2"
      element :strap_top, "block size-full rounded-t-[38px]"
      element :strap_bottom, "block size-full rounded-b-[38px]"
      element :stitches_top_outer, "absolute inset-x-4 top-2 bottom-0"
      element :stitches_top_inner, "absolute inset-x-6 top-1 bottom-0"
      element :stitches_bottom_outer, "absolute inset-x-4 top-0 bottom-2"
      element :stitches_bottom_inner, "absolute inset-x-6 inset-y-0"
      element :core, "absolute inset-x-7 inset-y-0"

      element :shadow, "pointer-events-none absolute inset-0 z-10 rounded-[86px]"
      element :case, "relative z-10 aspect-[0.88] rounded-[86px]"
      element :case_edge, "pointer-events-none absolute inset-[2px] rounded-[82px]"

      # The crown and its guard, the button under it, and the action button.
      element :crown_guard, "absolute top-1/2 -right-5 z-20 h-48 w-5 -translate-y-1/2 rounded-r-2xl"
      element :crown, "absolute top-[calc(50%-58px)] -right-5 z-30 h-14 w-6 cursor-pointer rounded-md transition-all " \
                      "hover:brightness-110 active:brightness-90 focus-visible:outline-2 " \
                      "focus-visible:outline-offset-2 focus-visible:outline-ring"
      element :grooves, "absolute inset-x-0.5 inset-y-1 flex flex-col justify-between"
      element :groove, "block h-px w-full"
      element :dots, "absolute top-1/2 right-0 flex -translate-y-1/2 flex-col gap-0.5 pr-0.5"
      element :dot, "block size-1 rounded-full bg-black/30"
      element :side_button, "absolute top-[calc(50%+14px)] -right-3.5 z-30 h-5 w-4 rounded-md"
      element :action, "absolute top-[calc(50%+8px)] -left-1.5 z-30 h-20 w-2 cursor-pointer rounded-full " \
                       "transition-all hover:brightness-110 active:brightness-90 focus-visible:outline-2 " \
                       "focus-visible:outline-offset-2 focus-visible:outline-ring"
      element :action_mark, "absolute inset-1.5 rounded-sm border border-white/50"
      element :lug_top, "absolute -top-2 left-1/2 h-4 w-14 -translate-x-1/2 rounded-t-lg"
      element :lug_bottom, "absolute -bottom-2 left-1/2 h-4 w-14 -translate-x-1/2 rounded-b-lg"
      element :lug_slot_top, "absolute bottom-0.5 left-1/2 h-1 w-10 -translate-x-1/2 rounded-full bg-black/30"
      element :lug_slot_bottom, "absolute top-0.5 left-1/2 h-1 w-10 -translate-x-1/2 rounded-full bg-black/30"

      # The bezel, the screen inside it and the face's own padding.
      element :bezel, "absolute inset-3 overflow-hidden rounded-[72px]"
      element :screen, "absolute inset-1 overflow-hidden rounded-[68px]"
      element :face, "relative size-full p-3"
      element :sensor, "absolute top-2 right-0 left-0 z-20 flex items-center justify-center"
      element :sensor_dot, "block size-1.5 rounded-full"

      # The compass ring: 36 arms from its middle, each with a mark at its
      # end and, every 30 degrees, a numeral kept upright.
      element :ring, "absolute inset-8 rounded-full"
      element :arm, "absolute top-0 left-1/2 h-1/2 origin-bottom -translate-x-1/2"
      element :tick, "absolute top-0 left-1/2 h-[5px] w-px -translate-x-1/2 data-major:h-2.5 data-major:w-0.5"
      element :numeral, "absolute top-3 left-1/2 -translate-x-1/2 text-[9px] font-semibold"
      element :numeral_text, "block"

      # The middle of the face: the time, or a complication's reading,
      # stacked in one cell so the one leaving stays in place.
      element :center, "absolute inset-0 grid place-items-center"
      element :time, "relative col-start-1 row-start-1 flex flex-col items-center"
      element :clock, "text-[48px] leading-none font-bold tracking-tight text-white"
      element :date, "mt-1 text-[11px] font-medium tracking-wide"
      element :detail, "relative col-start-1 row-start-1 flex w-full max-w-[min(220px,72%)] flex-col items-center " \
                       "justify-center px-2"
      element :reading, "relative hidden w-full flex-col items-center justify-center data-active:flex"
      element :reading_label, "text-center text-[11px] leading-tight font-medium tracking-wide"
      element :value, "mt-1 text-center text-[40px] leading-none font-bold tracking-tight text-white"
      element :reading_sublabel, "mt-1 text-center text-[12px] leading-tight font-medium"

      # A complication in each corner: its glyph, its value and a label.
      element :complication, "absolute z-10 flex cursor-pointer flex-col items-center gap-0.5 " \
                             "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"
      element :corner_top_left, "top-6 left-6"
      element :corner_top_right, "top-6 right-6"
      element :corner_bottom_left, "bottom-6 left-6"
      element :corner_bottom_right, "bottom-6 right-6"
      element :glyph_box, "block"
      element :glyph, "block size-4"
      element :complication_value, "block text-xs leading-none font-semibold text-white"
      element :complication_caption, "block text-[9px] leading-none font-medium"

      # The crosshair through the middle and the light across the glass.
      element :crosshair, "pointer-events-none absolute inset-0"
      element :crosshair_across, "absolute top-1/2 right-[22%] left-[22%] h-px bg-white/15"
      element :crosshair_down, "absolute top-[22%] bottom-[22%] left-1/2 w-px bg-white/15"
      element :glare, "pointer-events-none absolute inset-0 rounded-[40px]"
    end
  end
end

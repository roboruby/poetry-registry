# frozen_string_literal: true

module Community
  module CultUiAppleIphone17Pro
    # Style dictionary for the phone: the original's frame, bezel and
    # screen radii (55, 52 and 49 px), the status bar and the island's
    # three content layouts. The hardware's colours, the finishes, the
    # island's sizes and the springs are in the item's stylesheet, keyed
    # by slot, finish and size.
    class Style < Poetry::Core::Style
      base "relative shrink-0"

      element :shadow, "pointer-events-none absolute inset-0 rounded-[55px]"
      element :frame, "absolute inset-0 rounded-[55px] p-[3px]"
      element :bezel, "relative size-full overflow-hidden rounded-[52px] p-[3px]"
      element :screen, "relative size-full cursor-pointer overflow-hidden rounded-[49px] bg-white text-black"

      element :status_bar, "absolute inset-x-0 top-0 z-10 flex items-center justify-between px-6 pt-4 " \
                           "text-xs font-medium text-black"
      element :clock, "mt-1 ml-1 flex w-14 items-center gap-1"
      element :time, "text-[14px] font-semibold tracking-tight"
      element :indicators, "flex w-17 items-center justify-end gap-[5px]"
      element :signal, "flex items-end gap-px"
      element :signal_bar, "block w-[3px] rounded-[1px] bg-black opacity-30 data-on:opacity-100"
      element :wifi, "size-3.5 text-black"
      element :battery, "relative flex items-center"
      element :battery_case, "relative h-[12px] w-[24px] rounded-[4px] border ring-1 ring-white/5"
      element :battery_level, "absolute top-[1.2px] left-[1.2px]"
      element :battery_cap, "ml-[0.5px] h-[5px] w-[1.5px] rounded-r-sm bg-black/40"

      element :island, "absolute top-3 left-1/2 z-20 flex -translate-x-1/2 cursor-pointer items-center " \
                       "justify-center overflow-hidden bg-black outline-none focus-visible:ring-2 " \
                       "focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-white"
      element :camera, "absolute right-3"
      element :lens, "block size-[10px] rounded-full"
      element :content, "flex size-full items-center justify-center p-3 text-left text-white"
      element :panel, "flex size-full items-center justify-center"

      # Expanded: the app icon, the song, and the pause ring and skip.
      element :expanded, "size-full items-center justify-between gap-3 px-0.5"
      element :song, "flex min-w-0 items-center gap-2.5"
      element :app_icon, "flex size-9 shrink-0 items-center justify-center rounded-full"
      element :app_icon_glyph, "size-[18px] text-black"
      element :titles, "block min-w-0"
      element :artist, "block truncate text-[11px] text-white/65"
      element :title, "block truncate text-[14px] leading-tight font-semibold text-white"
      element :actions, "flex shrink-0 items-center gap-2"
      element :ring, "relative inline-flex size-10 items-center justify-center"
      element :ring_svg, "absolute inset-0 size-full -rotate-90"
      element :ring_track, "text-white/14"
      element :ring_button, "flex size-8 items-center justify-center rounded-full bg-white/14"
      element :pause_glyph, "size-3.5 text-white"
      element :skip, "flex size-9 items-center justify-center rounded-full bg-white/14 text-white"
      element :skip_glyph, "size-4"

      # Large: the artwork, the song and a waveform over the progress bar.
      element :large, "size-full flex-col justify-between gap-1 text-white"
      element :large_row, "flex items-center gap-2.5"
      element :large_art, "block size-14 shrink-0 rounded-xl"
      element :large_titles, "block min-w-0 flex-1"
      element :large_title, "block truncate text-[12px] font-semibold tracking-wide uppercase"
      element :large_artist, "block truncate text-[11px] text-white/55"
      element :waveform, "flex h-12 items-end gap-px"
      element :waveform_bar, "block w-1 min-w-px rounded-full"
      element :large_progress, "block space-y-1 px-2 pb-2"
      element :large_times, "flex justify-between text-[9px] font-medium text-white/45 tabular-nums"
      element :large_track, "block h-1 w-full overflow-hidden rounded-full bg-white/16"
      element :large_fill, "block h-full w-[41%] rounded-full bg-white"

      # Ultra: the elapsed time and the mark, the song with two buttons,
      # the scrubber and the five transport buttons.
      element :ultra, "size-full flex-col gap-2.5 text-white"
      element :ultra_top, "mt-0.5 flex items-center justify-between text-[10px] font-medium tabular-nums"
      element :ultra_elapsed, "ml-2 text-white/90"
      element :spotify_mark, "mr-2 size-[18px] shrink-0"
      element :ultra_row, "flex items-center gap-2.5"
      element :ultra_art, "block size-[40px] shrink-0 rounded-full"
      element :ultra_titles, "block min-w-0 flex-1"
      element :ultra_artist, "block text-[11px] text-white/65"
      element :ultra_title, "block text-[15px] leading-snug font-semibold tracking-tight text-white"
      element :ultra_buttons, "flex shrink-0 gap-2"
      element :control, "flex size-7.5 shrink-0 items-center justify-center rounded-full bg-white/14 text-white"
      element :control_glyph, "size-3.5 text-white/80"
      element :scrubber, "mb-1 flex justify-between gap-2 text-[10px] font-medium text-white/45 tabular-nums"
      element :scrubber_track, "relative flex h-4 w-full items-center"
      element :scrubber_rail, "mx-auto block h-1 w-full rounded-full bg-white/14"
      element :scrubber_fill, "absolute top-1/2 left-0 block h-1 w-[48%] -translate-y-1/2 rounded-l-full bg-white"
      element :scrubber_knob, "absolute top-1/2 left-[48%] z-10 block size-3.5 -translate-x-1/2 -translate-y-1/2 " \
                              "rounded-full border border-black/25 bg-white shadow-[0_1px_4px_rgba(0,0,0,0.4)]"
      element :transport, "mt-2 grid grid-cols-5 place-items-center gap-1"
      element :transport_small, "size-[15px]"
      element :transport_large, "size-[17px]"
      element :play_glyph, "ml-0.5 size-[17px] fill-current text-white"

      element :body, "absolute inset-0 flex flex-col pt-14"
      element :home_indicator, "absolute bottom-2 left-1/2 -translate-x-1/2"
      element :home_bar, "block h-1 w-32 rounded-full bg-black/80"

      element :power_button, "absolute top-[28%] -right-[3px] h-[65px] w-[3px] rounded-r-sm transition-shadow duration-200"
      element :rail_button, "absolute -left-[3px] isolate w-[3px] overflow-visible rounded-l-sm transition-shadow duration-200"
      element :highlight, "pointer-events-none absolute inset-0 rounded-[55px]"
    end
  end
end

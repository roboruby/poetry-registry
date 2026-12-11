# frozen_string_literal: true

module Community
  module CultUiGlobe
    # The globe's classes: a centred square up to 520 px; the ring of text
    # behind the globe, up to 300 px; the canvas, which fades in once the
    # controller has drawn it; the title and its scanlines over the globe;
    # and the chips over the places, filled for a marker and outlined for an
    # arc. Where a chip sits, its fade, the title's size and glow, the
    # scanlines and the ring's turn live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative isolate mx-auto aspect-square w-full max-w-130"
      element :orbit, "pointer-events-none absolute inset-0 z-0 flex items-center justify-center"
      element :ring, "size-full max-h-75 max-w-75 text-chart-3 dark:text-chart-2"
      element :orbit_text, "fill-current font-mono text-[8.5px] font-medium uppercase tracking-[0.22em]"
      element :canvas, "relative z-1 block size-full cursor-grab touch-none opacity-0 outline-none transition-opacity duration-500 " \
                       "contain-[layout_paint_size] focus-visible:ring-2 focus-visible:ring-ring data-[dragging]:cursor-grabbing " \
                       "data-[ready]:opacity-100 motion-reduce:transition-none"
      element :title, "pointer-events-none absolute inset-0 z-2 flex items-center justify-center"
      element :heading, "relative z-0 text-center font-mono font-extrabold tracking-[-0.07em] text-chart-3 dark:text-chart-2"
      element :scanlines, "pointer-events-none absolute inset-0 z-10 opacity-38 mix-blend-soft-light dark:opacity-25"
      element :marker, "pointer-events-none z-3 rounded-sm border border-chart-4/80 bg-chart-3 px-2 py-1 font-mono text-[9px] " \
                       "uppercase tracking-wide text-background shadow-sm sm:text-[10px] dark:border-chart-2/70 dark:bg-chart-2"
      element :arc, "pointer-events-none z-3 rounded-sm border-2 border-chart-3 bg-background px-1.5 py-0.5 font-mono text-[8px] " \
                    "uppercase tracking-wide text-chart-3 shadow-sm sm:text-[9px] dark:border-chart-2 dark:bg-card dark:text-chart-2"
    end
  end
end

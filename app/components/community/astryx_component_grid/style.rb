# frozen_string_literal: true

module Community
  module AstryxComponentGrid
    # A grid container, and the span it renders for an item that spans
    # tracks: a one-column grid of its own that may shrink below its
    # content and fills its cell. The maps below are the classes the
    # component picks from by value: the tracks (read from the custom
    # properties its <style> block sets), the spacing scale's steps as gap
    # utilities (calc(var(--spacing) * N), the original's --spacing-N),
    # the alignment in a cell, and the spans. They are written out whole so
    # the stylesheet build finds every class.
    class Style < Poetry::Core::Style
      base "grid"

      element :span, "grid min-w-0 grid-cols-[minmax(0,1fr)] h-full"

      # The computed template and row height, and the one column a grid
      # has unset (1fr, so an item's least width can widen it, as in the
      # original).
      TRACKS = "grid-cols-[var(--astryx-component-grid-columns)]"
      ROW_HEIGHT = "auto-rows-[var(--astryx-component-grid-row-height)]"
      ONE_TRACK = "grid-cols-[1fr]"

      # Each spacing step's class, per gap.
      GAP = {
        0 => "gap-0", 0.5 => "gap-0.5", 1 => "gap-1", 1.5 => "gap-1.5", 2 => "gap-2", 3 => "gap-3",
        4 => "gap-4", 5 => "gap-5", 6 => "gap-6", 8 => "gap-8", 10 => "gap-10"
      }.freeze
      ROW_GAP = {
        0 => "gap-y-0", 0.5 => "gap-y-0.5", 1 => "gap-y-1", 1.5 => "gap-y-1.5", 2 => "gap-y-2", 3 => "gap-y-3",
        4 => "gap-y-4", 5 => "gap-y-5", 6 => "gap-y-6", 8 => "gap-y-8", 10 => "gap-y-10"
      }.freeze
      COLUMN_GAP = {
        0 => "gap-x-0", 0.5 => "gap-x-0.5", 1 => "gap-x-1", 1.5 => "gap-x-1.5", 2 => "gap-x-2", 3 => "gap-x-3",
        4 => "gap-x-4", 5 => "gap-x-5", 6 => "gap-x-6", 8 => "gap-x-8", 10 => "gap-x-10"
      }.freeze

      # Where an item sits in its cell: align-items and justify-items.
      ALIGN = { start: "items-start", center: "items-center", end: "items-end", stretch: "items-stretch" }.freeze
      JUSTIFY = {
        start: "justify-items-start", center: "justify-items-center",
        end: "justify-items-end", stretch: "justify-items-stretch"
      }.freeze

      # A span's columns (full runs first to last) and rows.
      SPAN_COLUMNS = {
        1 => "col-span-1", 2 => "col-span-2", 3 => "col-span-3", 4 => "col-span-4", 5 => "col-span-5",
        6 => "col-span-6", 7 => "col-span-7", 8 => "col-span-8", 9 => "col-span-9", 10 => "col-span-10",
        11 => "col-span-11", 12 => "col-span-12", full: "col-span-full"
      }.freeze
      SPAN_ROWS = {
        1 => "row-span-1", 2 => "row-span-2", 3 => "row-span-3", 4 => "row-span-4", 5 => "row-span-5",
        6 => "row-span-6", 7 => "row-span-7", 8 => "row-span-8", 9 => "row-span-9", 10 => "row-span-10",
        11 => "row-span-11", 12 => "row-span-12"
      }.freeze
    end
  end
end

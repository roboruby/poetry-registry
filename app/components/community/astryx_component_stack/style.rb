# frozen_string_literal: true

module Community
  module AstryxComponentStack
    # A flex container: a column or a row, and how it wraps. The maps below
    # are the classes the component picks from by value: alignment on each
    # flex axis, and the spacing scale's steps as gap and padding utilities
    # (calc(var(--spacing) * N), the original's --spacing-N). They are
    # written out whole so the stylesheet build finds every class.
    class Style < Poetry::Core::Style
      base "flex"

      variant :direction, vertical: "flex-col", horizontal: "flex-row"
      variant :wrap, nowrap: "flex-nowrap", wrap: "flex-wrap", wrap_reverse: "flex-wrap-reverse"

      # The main axis: justify-content.
      JUSTIFY = {
        start: "justify-start", center: "justify-center", end: "justify-end",
        between: "justify-between", around: "justify-around", evenly: "justify-evenly"
      }.freeze

      # The cross axis: align-items.
      ITEMS = { start: "items-start", center: "items-center", end: "items-end", stretch: "items-stretch" }.freeze

      # Each spacing step's class, per property.
      GAP = {
        0 => "gap-0", 0.5 => "gap-0.5", 1 => "gap-1", 1.5 => "gap-1.5", 2 => "gap-2", 3 => "gap-3",
        4 => "gap-4", 5 => "gap-5", 6 => "gap-6", 8 => "gap-8", 10 => "gap-10"
      }.freeze
      PADDING_INLINE_START = {
        0 => "ps-0", 0.5 => "ps-0.5", 1 => "ps-1", 1.5 => "ps-1.5", 2 => "ps-2", 3 => "ps-3",
        4 => "ps-4", 5 => "ps-5", 6 => "ps-6", 8 => "ps-8", 10 => "ps-10"
      }.freeze
      PADDING_INLINE_END = {
        0 => "pe-0", 0.5 => "pe-0.5", 1 => "pe-1", 1.5 => "pe-1.5", 2 => "pe-2", 3 => "pe-3",
        4 => "pe-4", 5 => "pe-5", 6 => "pe-6", 8 => "pe-8", 10 => "pe-10"
      }.freeze
      PADDING_BLOCK_START = {
        0 => "pt-0", 0.5 => "pt-0.5", 1 => "pt-1", 1.5 => "pt-1.5", 2 => "pt-2", 3 => "pt-3",
        4 => "pt-4", 5 => "pt-5", 6 => "pt-6", 8 => "pt-8", 10 => "pt-10"
      }.freeze
      PADDING_BLOCK_END = {
        0 => "pb-0", 0.5 => "pb-0.5", 1 => "pb-1", 1.5 => "pb-1.5", 2 => "pb-2", 3 => "pb-3",
        4 => "pb-4", 5 => "pb-5", 6 => "pb-6", 8 => "pb-8", 10 => "pb-10"
      }.freeze
    end
  end
end

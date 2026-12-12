# frozen_string_literal: true

module Community
  module AstryxComponentSection
    # The outer box carries no look of its own: it takes the host's size
    # classes and the item's stylesheet bleeds it out of its container. The
    # painted box fills it and takes the fill, the dividers and the padding
    # picked by value from the maps below. A padding step sets the padding
    # the box publishes (--astryx-container-padding-*), which the
    # stylesheet pads the box with; the propagated step is what a section
    # inside it falls back to; the step is padding: alone, which sets the
    # layout insets. They are written out whole so the stylesheet build
    # finds every class.
    class Style < Poetry::Core::Style
      element :container, "h-full"

      # The fill of each variant.
      FILL = { section: "bg-background", transparent: "bg-transparent", muted: "bg-muted" }.freeze

      # A 1px rule on each side, in the theme's border colour.
      DIVIDER = { top: "border-t", bottom: "border-b", start: "border-s", end: "border-e" }.freeze
      DIVIDER_COLOR = "border-border"

      # With a minimum height, the outer box becomes a column and the
      # painted box grows to the height it reaches.
      FILL_ROOT = "flex flex-col"
      FILL_CONTAINER = "grow min-h-0"

      # Each spacing step's class, per published edge.
      INLINE_START = {
        0 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*2)]",
        3 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*3)]",
        4 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*4)]",
        5 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*5)]",
        6 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*6)]",
        8 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*8)]",
        10 => "[--astryx-container-padding-inline-start:calc(var(--spacing)*10)]"
      }.freeze
      INLINE_END = {
        0 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*2)]",
        3 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*3)]",
        4 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*4)]",
        5 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*5)]",
        6 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*6)]",
        8 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*8)]",
        10 => "[--astryx-container-padding-inline-end:calc(var(--spacing)*10)]"
      }.freeze
      BLOCK_START = {
        0 => "[--astryx-container-padding-block-start:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-container-padding-block-start:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-container-padding-block-start:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-container-padding-block-start:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-container-padding-block-start:calc(var(--spacing)*2)]",
        3 => "[--astryx-container-padding-block-start:calc(var(--spacing)*3)]",
        4 => "[--astryx-container-padding-block-start:calc(var(--spacing)*4)]",
        5 => "[--astryx-container-padding-block-start:calc(var(--spacing)*5)]",
        6 => "[--astryx-container-padding-block-start:calc(var(--spacing)*6)]",
        8 => "[--astryx-container-padding-block-start:calc(var(--spacing)*8)]",
        10 => "[--astryx-container-padding-block-start:calc(var(--spacing)*10)]"
      }.freeze
      BLOCK_END = {
        0 => "[--astryx-container-padding-block-end:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-container-padding-block-end:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-container-padding-block-end:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-container-padding-block-end:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-container-padding-block-end:calc(var(--spacing)*2)]",
        3 => "[--astryx-container-padding-block-end:calc(var(--spacing)*3)]",
        4 => "[--astryx-container-padding-block-end:calc(var(--spacing)*4)]",
        5 => "[--astryx-container-padding-block-end:calc(var(--spacing)*5)]",
        6 => "[--astryx-container-padding-block-end:calc(var(--spacing)*6)]",
        8 => "[--astryx-container-padding-block-end:calc(var(--spacing)*8)]",
        10 => "[--astryx-container-padding-block-end:calc(var(--spacing)*10)]"
      }.freeze
      # padding:'s step on the painted box alone (the stylesheet resets it
      # on every box, so it never reaches a section inside): the layout
      # insets read it before the theme's chain.
      STEP = {
        0 => "[--astryx-component-section-step:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-component-section-step:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-component-section-step:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-component-section-step:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-component-section-step:calc(var(--spacing)*2)]",
        3 => "[--astryx-component-section-step:calc(var(--spacing)*3)]",
        4 => "[--astryx-component-section-step:calc(var(--spacing)*4)]",
        5 => "[--astryx-component-section-step:calc(var(--spacing)*5)]",
        6 => "[--astryx-component-section-step:calc(var(--spacing)*6)]",
        8 => "[--astryx-component-section-step:calc(var(--spacing)*8)]",
        10 => "[--astryx-component-section-step:calc(var(--spacing)*10)]"
      }.freeze
      PROPAGATED = {
        0 => "[--astryx-component-section-propagated:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-component-section-propagated:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-component-section-propagated:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-component-section-propagated:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-component-section-propagated:calc(var(--spacing)*2)]",
        3 => "[--astryx-component-section-propagated:calc(var(--spacing)*3)]",
        4 => "[--astryx-component-section-propagated:calc(var(--spacing)*4)]",
        5 => "[--astryx-component-section-propagated:calc(var(--spacing)*5)]",
        6 => "[--astryx-component-section-propagated:calc(var(--spacing)*6)]",
        8 => "[--astryx-component-section-propagated:calc(var(--spacing)*8)]",
        10 => "[--astryx-component-section-propagated:calc(var(--spacing)*10)]"
      }.freeze
    end
  end
end

# frozen_string_literal: true

module Community
  module AstryxComponentLayoutHeader
    # The shell keeps its height in the layout's column; the item's
    # stylesheet draws its rule and pads the inner box. A padding step sets
    # the value the inner box reads ahead of the layout's inset, on every
    # edge or on the bottom edge alone; the classes are written out whole
    # so the stylesheet build finds every one.
    class Style < Poetry::Core::Style
      base "shrink-0"
      element :inner, "box-border mx-auto"

      # Each spacing step's class, for padding: on every edge.
      PADDING = {
        0 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*2)]",
        3 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*3)]",
        4 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*4)]",
        5 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*5)]",
        6 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*6)]",
        8 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*8)]",
        10 => "[--astryx-component-layout-header-padding:calc(var(--spacing)*10)]"
      }.freeze
      # Each spacing step's class, for padding_block_end: on the bottom edge.
      PADDING_BLOCK_END = {
        0 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*2)]",
        3 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*3)]",
        4 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*4)]",
        5 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*5)]",
        6 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*6)]",
        8 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*8)]",
        10 => "[--astryx-component-layout-header-padding-block-end:calc(var(--spacing)*10)]"
      }.freeze
    end
  end
end

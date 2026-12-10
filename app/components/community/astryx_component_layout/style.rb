# frozen_string_literal: true

module Community
  module AstryxComponentLayout
    # The outer box carries no look of its own: the item's stylesheet
    # bleeds it out of its container and gives it its height. The column
    # and the row are flex boxes, the content region fills the row and
    # may shrink below its content so a part inside can scroll, and the
    # other regions' wrappers lay out as their content. A padding step
    # sets the inset the layout publishes for its own regions; the classes
    # are written out whole so the stylesheet build finds every one.
    class Style < Poetry::Core::Style
      element :inner, "flex flex-col"
      element :middle, "flex flex-row flex-1 min-h-0"
      element :area, "contents"
      element :content, "grow min-h-0 min-w-0"

      # Each spacing step's class, per published axis.
      PADDING_X = {
        0 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*2)]",
        3 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*3)]",
        4 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*4)]",
        5 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*5)]",
        6 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*6)]",
        8 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*8)]",
        10 => "[--astryx-layout-padding-own-outer-x:calc(var(--spacing)*10)]"
      }.freeze
      PADDING_Y = {
        0 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*2)]",
        3 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*3)]",
        4 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*4)]",
        5 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*5)]",
        6 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*6)]",
        8 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*8)]",
        10 => "[--astryx-layout-padding-own-outer-y:calc(var(--spacing)*10)]"
      }.freeze
    end
  end
end

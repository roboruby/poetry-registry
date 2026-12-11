# frozen_string_literal: true

module Community
  module AstryxComponentToolbar
    # The row's layout, the lanes, the edge compensation and the hint are
    # the item's stylesheet, keyed on the data-slot and data attributes. The
    # gap is a class per step that sets the one length the row and its
    # lanes read, written out whole so the stylesheet build finds it.
    class Style < Poetry::Core::Style
      element :start, ""
      element :center, ""
      element :end, ""
      element :hint, ""
      element :hint_keys, ""
      element :hint_label, ""

      GAP = {
        0 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*0)]",
        0.5 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*0.5)]",
        1 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*1)]",
        1.5 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*1.5)]",
        2 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*2)]",
        3 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*3)]",
        4 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*4)]",
        5 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*5)]",
        6 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*6)]",
        8 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*8)]",
        10 => "[--astryx-component-toolbar-gap:calc(var(--spacing)*10)]"
      }.freeze
    end
  end
end

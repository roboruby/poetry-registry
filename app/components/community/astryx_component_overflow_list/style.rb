# frozen_string_literal: true

module Community
  module AstryxComponentOverflowList
    # The class the item's stylesheet reads: the row, the items' boxes, the
    # indicator's box and the count are rules on this class, the root's data
    # attributes and the parts' slots. The gap is a Tailwind gap utility per
    # step of the spacing scale, written out whole so the stylesheet build
    # finds it.
    class Style < Poetry::Core::Style
      base "astryx-component-overflow-list"

      element :item, ""
      element :overflow, ""
      element :count, ""

      GAP = {
        0 => "gap-0",
        0.5 => "gap-0.5",
        1 => "gap-1",
        1.5 => "gap-1.5",
        2 => "gap-2",
        3 => "gap-3",
        4 => "gap-4",
        5 => "gap-5",
        6 => "gap-6",
        8 => "gap-8",
        10 => "gap-10"
      }.freeze
    end
  end
end

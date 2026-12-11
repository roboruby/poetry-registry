# frozen_string_literal: true

module Community
  module AstryxComponentStackItem
    class Preview < Poetry::Core::Preview::Base
      BOX = "rounded-xl border bg-card p-3 text-sm"

      def default = render_component(class: BOX) { "Static: keeps its own size" }
      def fill = render_component(size: :fill, class: BOX) { "Fill: takes the space the others leave" }
      def centered = render_component(cross_align_self: :center, class: BOX) { "Centered on the cross axis" }
      def scrollable = render_component(scrollable: true, label: "Notes", class: "h-24 #{BOX}") { "A long note that scrolls when it is taller than its item. " * 8 }
    end
  end
end

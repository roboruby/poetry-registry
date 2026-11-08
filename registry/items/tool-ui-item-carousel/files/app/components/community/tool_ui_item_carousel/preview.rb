# frozen_string_literal: true

module Community
  module ToolUiItemCarousel
    class Preview < Poetry::Core::Preview::Base
      ITEMS = [
        { id: "a", name: "Sage", subtitle: "Calm green", color: "var(--chart-1)", actions: [ { id: "pick", label: "Pick" } ] },
        { id: "b", name: "Harbor", subtitle: "Deep blue", color: "var(--chart-3)", actions: [ { id: "pick", label: "Pick" } ] },
        { id: "c", name: "Ink", subtitle: "Near black", color: "var(--chart-5)", actions: [ { id: "pick", label: "Pick" } ] }
      ].freeze

      def default
        render_component(id: "preview", title: "Palettes", description: "Three swatches", items: ITEMS)
      end

      def empty
        render_component(id: "preview-empty", items: [])
      end
    end
  end
end

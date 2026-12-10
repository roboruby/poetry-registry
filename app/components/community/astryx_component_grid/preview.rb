# frozen_string_literal: true

module Community
  module AstryxComponentGrid
    class Preview < Poetry::Core::Preview::Base
      TILE = "flex h-12 items-center rounded-md bg-muted px-3 text-sm text-muted-foreground"

      def default = render_component(columns: 3, gap: 2, class: "w-full max-w-100") { |grid| tiles(grid.helpers, 6) }
      def responsive = render_component(columns: { min_width: 160, max: 3 }, gap: 4, class: "w-full") { |grid| tiles(grid.helpers, 5) }

      def spans
        render_component(columns: 3, gap: 3, class: "w-full max-w-100") do |grid|
          view = grid.helpers
          view.safe_join([
            grid.span(columns: 2) { view.tag.div("Spans 2 columns", class: TILE) },
            view.tag.div("1 col", class: TILE),
            grid.span(columns: :full) { view.tag.div("Spans every column", class: TILE) }
          ])
        end
      end

      private

      def tiles(view, number)
        view.safe_join(Array.new(number) { view.tag.div("Item #{_1 + 1}", class: TILE) })
      end
    end
  end
end

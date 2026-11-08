# frozen_string_literal: true

module Community
  module MagicuiRetroGrid
    class Preview < Poetry::Core::Preview::Base
      self.container_class = "relative h-80 w-full overflow-hidden rounded-lg border bg-background"

      def default = render_component

      def steep = render_component(angle: 80, cell_size: 40, opacity: 0.7)

      def colored = render_component(light_line_color: "var(--chart-2)", dark_line_color: "var(--chart-3)", opacity: 0.8)
    end
  end
end

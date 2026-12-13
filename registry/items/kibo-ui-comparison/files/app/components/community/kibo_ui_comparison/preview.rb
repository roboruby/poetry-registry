# frozen_string_literal: true

module Community
  module KiboUiComparison
    class Preview < Poetry::Core::Preview::Base
      def default = render_comparison

      def hover = render_comparison(mode: :hover)

      private

      def render_comparison(**options)
        render_component(class: "aspect-video rounded-lg border", **options) do |comparison|
          comparison.with_left_item { comparison.helpers.tag.div("Left item", class: "grid size-full place-items-center bg-muted") }
          comparison.with_right_item { comparison.helpers.tag.div("Right item", class: "grid size-full place-items-center bg-accent") }
        end
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module AstryxComponentCarousel
    # Steps in a row with the pills, the same row snapping, and a gallery
    # that wraps round with a gutter.
    class Preview < Poetry::Core::Preview::Base
      STEPS = %w[Design Develop Test Deploy Monitor].freeze

      def default = row(label: "Workflow steps", gap: 2)
      def snap = row(label: "Workflow steps", gap: 2, snap: true)
      def looping = row(label: "Workflow steps", gap: 2, padding: 2, looping: true)

      private

      def row(**options)
        render_component(**options, class: "w-96") do |carousel|
          STEPS.each do |step|
            carousel.with_item { tag.div(step, class: "w-40 rounded-xl border bg-card p-3 text-sm font-semibold") }
          end
        end
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module MotionPrimitivesAnimatedGroup
    class Preview < Poetry::Core::Preview::Base
      def slide
        render_component(preset: :slide, class: "grid grid-cols-3 gap-3") do |group|
          %w[One Two Three].each do |label|
            group.with_item { tag.div(label, class: "rounded-lg border bg-card p-4 text-center") }
          end
        end
      end
    end
  end
end

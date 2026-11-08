# frozen_string_literal: true

module Community
  module MotionPrimitivesCarousel
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Numbers", class: "mx-12 w-64") do |carousel|
          4.times do |n|
            carousel.with_item(classes: "p-4") do
              tag.div(n + 1, class: "flex aspect-square items-center justify-center border")
            end
          end
        end
      end
    end
  end
end

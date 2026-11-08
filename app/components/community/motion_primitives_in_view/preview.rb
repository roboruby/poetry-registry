# frozen_string_literal: true

module Community
  module MotionPrimitivesInView
    class Preview < Poetry::Core::Preview::Base
      def slide_up
        render_component(effect: :slide_up, once: true) do
          tag.div("Revealed on scroll", class: "rounded-lg border bg-card p-6")
        end
      end
    end
  end
end

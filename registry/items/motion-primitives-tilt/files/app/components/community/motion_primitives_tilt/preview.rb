# frozen_string_literal: true

module Community
  module MotionPrimitivesTilt
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "max-w-xs") do
          tag.div("Hover me", class: "rounded-xl border bg-card p-6 text-card-foreground")
        end
      end

      def reversed
        render_component(rotation_factor: 8, reverse: true, class: "max-w-xs") do
          tag.div("Reversed", class: "rounded-xl border bg-card p-6 text-card-foreground")
        end
      end
    end
  end
end

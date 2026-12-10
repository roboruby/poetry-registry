# frozen_string_literal: true

module Community
  module CultUiBgAnimatedGradient
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "h-96 rounded-lg bg-background")
      end

      def three_gradients
        render_component(animation_duration: 8, class: "h-96 rounded-lg bg-background", gradients: [
                           { center_x: 20, center_y: 20, stops: [ { color: "#3498DB", position: 0 }, { color: "transparent", position: 60 } ] },
                           { center_x: 80, center_y: 50, stops: [ { color: "#1ABC9C", position: 0 }, { color: "transparent", position: 60 } ] },
                           { center_x: 40, center_y: 90, stops: [ { color: "#2980B9", position: 0 }, { color: "transparent", position: 60 } ] }
                         ])
      end

      def with_content
        render_component(class: "flex h-96 items-center justify-center rounded-lg bg-background", gradients: [
                           { center_x: 30, center_y: 70, stops: [ { color: "var(--chart-1)", position: 0 }, { color: "transparent", position: 70 } ] },
                           { center_x: 70, center_y: 30, stops: [ { color: "var(--chart-4)", position: 0 }, { color: "transparent", position: 70 } ] }
                         ]) { "Content above the gradient" }
      end
    end
  end
end

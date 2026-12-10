# frozen_string_literal: true

module Community
  module CultUiAiBlobWarp
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Assistant")
      end

      def warm
        render_component(label: "Assistant", class: "size-14", colors: %w[#fda4af #fb923c #f472b6 #fecdd3])
      end

      def stripes
        render_component(class: "size-14", shape: :stripes, speed: 2, pulse_duration: 1.65)
      end
    end
  end
end

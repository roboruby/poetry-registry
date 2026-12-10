# frozen_string_literal: true

module Community
  module CultUiColorPicker
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(value: "#FF9500")
      end

      def from_hsl
        render_component(value: "hsl(240 10% 3.9%)")
      end

      def in_a_form
        render_component(value: "#007AFF", name: "theme[accent]")
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module KiboUiColorPicker
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "max-w-sm rounded-md border bg-background p-4 shadow-sm")
      end

      def see_through_in_rgb
        render_component(value: "rgba(0, 102, 255, 0.5)", mode: "rgb",
                         class: "max-w-sm rounded-md border bg-background p-4 shadow-sm")
      end

      def in_a_form
        render_component(value: "#16A34A", name: "brand_color", mode: "hsl", selection_class: "h-48")
      end
    end
  end
end

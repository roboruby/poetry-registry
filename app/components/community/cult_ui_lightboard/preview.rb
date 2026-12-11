# frozen_string_literal: true

module Community
  module CultUiLightboard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Hello World", rows: 7, update_interval: 150)
      end

      def sketchpad
        render_component(text: "", label: "Sketchpad", rows: 22, light_size: 6, gap: 2, drawing: true, paused: true,
                         colors: { draw_line: "#6CF2E8" })
      end

      def seven_segment
        render_component(text: "1010 0110", font: :seven_segment, rows: 10, light_size: 3, gap: 1, paused: false,
                         colors: { background: "#001a00", text_dim: "#00ff00", text_bright: "#003300" })
      end
    end
  end
end

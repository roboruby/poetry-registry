# frozen_string_literal: true

module Community
  module AstryxComponentSlider
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(id: "preview-volume", name: "volume", label: "Volume", value: 50)
      def range = render_component(id: "preview-price", name: "price", label: "Price range", values: [ 20, 80 ])

      def marks
        render_component(id: "preview-marks", name: "volume", label: "Volume", value: 50,
                         marks: [ 0, 25, 50, 75, 100 ].map { { value: it, label: it.to_s } })
      end

      def text
        render_component(id: "preview-temperature", name: "temperature", label: "Temperature", value: 72, min: 60, max: 90,
                         value_display: :text, value_format: "%{value}°F")
      end

      def status
        render_component(id: "preview-cpu", name: "cpu", label: "CPU Usage", value: 95, status: :error,
                         status_message: "CPU usage is critically high")
      end

      def vertical = render_component(id: "preview-level", name: "level", label: "Level", value: 40, orientation: :vertical)

      def disabled
        render_component(id: "preview-locked", name: "locked", label: "Volume", value: 50, disabled: true,
                         disabled_message: "Volume is locked while sharing your screen")
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module AssistantUiElementsMapAnswer
    class Preview < Poetry::Core::Preview::Base
      PINS = [
        { id: "station", label: "Lisbon Santa Apolonia", detail: "start", x: 18, y: 70 },
        { id: "cafe", label: "Fabrica Coffee Roasters", detail: "1.2 km", x: 44, y: 38 },
        { id: "museum", label: "MAAT Museum", detail: "3.8 km", x: 72, y: 58 }
      ].freeze

      def default
        render_component(pins: PINS, active_id: "cafe", route: true, selectable: true)
      end

      def read_only
        render_component(pins: PINS.first(2), active_id: "station")
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiDottedMap
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Offices", pulse: true, markers: [
          { lat: 40.71, lng: -74.01, size: 0.4 }, { lat: 51.51, lng: -0.13, size: 0.4 },
          { lat: 35.68, lng: 139.65, size: 0.4 }, { lat: -33.87, lng: 151.21, size: 0.4 }
        ])
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module ToolUiGeoMap
    class Preview < Poetry::Core::Preview::Base
      MARKERS = [
        { id: "sightglass", lat: 37.7770, lng: -122.4085, label: "Sightglass", description: "Roastery and bar in SoMa." },
        { id: "blue-bottle", lat: 37.7825, lng: -122.4076, label: "Blue Bottle", description: "Pour-overs off Mint Plaza." },
        { id: "ritual", lat: 37.7564, lng: -122.4213, label: "Ritual", description: "Valencia Street espresso." }
      ].freeze

      def default
        render_component(title: "Coffee in San Francisco", description: "Three roasters within a short walk.", markers: MARKERS)
      end
    end
  end
end

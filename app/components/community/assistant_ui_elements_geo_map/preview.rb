# frozen_string_literal: true

module Community
  module AssistantUiElementsGeoMap
    class Preview < Poetry::Core::Preview::Base
      LISBON = [
        { id: "time-out", lat: 38.7071, lng: -9.1459, label: "Time Out Market", description: "Food hall at Cais do Sodré" },
        { id: "lx", lat: 38.7036, lng: -9.1783, label: "LX Factory", description: "Shops and cafés in an old textile mill" },
        { id: "belem", lat: 38.6916, lng: -9.2160, label: "Torre de Belém", description: "16th-century fortified tower" }
      ].freeze

      def default
        render_component(places: LISBON, routes: [ { id: "walk", points: LISBON.map { [ it[:lat], it[:lng] ] }, label: "Riverside walk" } ])
      end

      def one_place
        render_component(places: [ { id: "hq", lat: 37.7897, lng: -122.3942, label: "Office", description: "Mission Street, San Francisco" } ], height: 200)
      end
    end
  end
end

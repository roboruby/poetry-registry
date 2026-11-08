# frozen_string_literal: true

module Community
  module ManifestMapCarousel
    class Preview < Poetry::Core::Preview::Base
      HOTELS = [
        { name: "The Embarcadero Grand", subtitle: "Embarcadero", image: "https://images.unsplash.com/photo-1566073771259-6a8506099945?w=400",
          price: 329, price_label: "$329 per night", price_subtext: "USD · Includes taxes and fees", rating: 9.1, coordinates: [ 37.7935, -122.3938 ] },
        { name: "Hotel Nob Hill", subtitle: "Nob Hill", image: "https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=400",
          price: 275, price_label: "$275 per night", price_subtext: "USD · Includes taxes and fees", rating: 8.7, coordinates: [ 37.7925, -122.4138 ] },
        { name: "Mission Street Inn", subtitle: "Mission District", image: "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=400",
          price: 189, price_label: "$189 per night", price_subtext: "USD · Includes taxes and fees", rating: 8.2, coordinates: [ 37.7599, -122.4148 ] }
      ].freeze

      def default
        render_component(locations: HOTELS, center: [ 37.7749, -122.4194 ], zoom: 12)
      end

      def fullscreen
        render_component(locations: HOTELS, center: [ 37.7749, -122.4194 ], zoom: 12, display_mode: :fullscreen, title: "Hotels in San Francisco",
          filters: [ { id: "area", title: "Neighborhood", options: HOTELS.map { _1[:subtitle] }, field: :subtitle } ], class: "h-[600px]")
      end
    end
  end
end

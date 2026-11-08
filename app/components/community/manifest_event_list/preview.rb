# frozen_string_literal: true

module Community
  module ManifestEventList
    class Preview < Poetry::Core::Preview::Base
      EVENTS = [
        { title: "NEON Vol. 9", category: "Music", venue: "Echoplex", neighborhood: "Echo Park", city: "Los Angeles",
          date_time: "Tonight 9:00 PM - 3:00 AM", price_range: "$45 - $150", image: "https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=800",
          coordinates: [ 34.0781, -118.2606 ], vibe_tags: [ "High energy", "Late night" ], event_signal: "going-fast", organizer_rating: 4.8, review_count: 12_453 },
        { title: "The Midnight Show", category: "Comedy", venue: "The Comedy Underground", neighborhood: "Santa Monica", city: "Los Angeles",
          date_time: "Tonight 10:00 PM - 12:00 AM", price_range: "$15 - $35", image: "https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=800",
          coordinates: [ 34.0195, -118.4912 ], vibe_tags: [ "Social", "Late night" ], event_signal: "popular", organizer_rating: 4.7, review_count: 3241 },
        { title: "Lakers vs Celtics", category: "Sports", venue: "Crypto.com Arena", neighborhood: "Downtown", city: "Los Angeles",
          date_time: "Friday 7:30 PM - 10:30 PM", price_range: "$125 - $850", image: "https://images.unsplash.com/photo-1546519638-68e109498ffc?w=800",
          coordinates: [ 34.0430, -118.2673 ], vibe_tags: [ "High energy", "Social", "Premium" ], event_signal: "sales-end-soon", organizer_rating: 4.5, review_count: 2341 },
        { title: "Dawn Flow: Griffith Park", category: "Classes", venue: "Griffith Park", neighborhood: "Los Feliz", city: "Los Angeles",
          date_time: "Tomorrow 6:00 AM - 8:00 AM", price_range: "Free", image: "https://images.unsplash.com/photo-1545205597-3d9d02c29597?w=800",
          coordinates: [ 34.1365, -118.2943 ], vibe_tags: [ "Chill", "Wellness", "Outdoor" ], organizer_rating: 4.9, review_count: 8764 }
      ].freeze

      def default = render_component(title: "Events near you", events: EVENTS)

      def grid = render_component(title: "Events near you", events: EVENTS, variant: :grid)

      def carousel = render_component(title: "Events near you", events: EVENTS, variant: :carousel)

      def fullwidth = render_component(title: "Events in Los Angeles", events: EVENTS, variant: :fullwidth, class: "h-[600px]")
    end
  end
end

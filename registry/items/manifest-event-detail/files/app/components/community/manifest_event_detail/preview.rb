# frozen_string_literal: true

module Community
  module ManifestEventDetail
    class Preview < Poetry::Core::Preview::Base
      EVENT = {
        title: "Sunglasses at Night: Underground Techno", category: "Nightlife", venue: "The White Rabbit",
        neighborhood: "The Woodlands", city: "Houston, TX", price_range: "$15 - $30",
        images: [ "https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=800",
                  "https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=800" ],
        vibe_tags: [ "High energy", "Late night" ], event_signal: "going-fast", attendees_count: 537,
        organizer: { name: "Midnight Lovers", rating: 4.5, review_count: 1067, verified: true },
        venue_details: { name: "The White Rabbit", address: "8827 Nasher Ave", city: "Houston TX", coordinates: { lat: 29.7604, lng: -95.3698 } }
      }.freeze

      def default = render_component(event: EVENT.merge(start_date_time: 2.days.from_now.change(hour: 22)))
      def without_map = render_component(event: EVENT, show_map: false, back_url: "#")
    end
  end
end

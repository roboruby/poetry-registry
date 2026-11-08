# frozen_string_literal: true

module Community
  module ManifestEventCard
    class Preview < Poetry::Core::Preview::Base
      EVENT = {
        title: "NEON Vol. 9", category: "Music", venue: "Echoplex", neighborhood: "Echo Park", city: "Los Angeles",
        date_time: "Tonight 9:00 PM - 3:00 AM", price_range: "$45 - $150",
        vibe_tags: [ "High energy", "Late night", "Dressy" ], event_signal: "going-fast",
        organizer_rating: 4.8, review_count: 12_453
      }.freeze

      def default = render_component(**EVENT)

      def compact = render_component(**EVENT, variant: "compact")

      def horizontal = render_component(**EVENT, variant: "horizontal")

      def covered = render_component(**EVENT, variant: "covered")
    end
  end
end

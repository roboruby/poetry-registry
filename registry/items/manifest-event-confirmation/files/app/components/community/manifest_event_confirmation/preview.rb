# frozen_string_literal: true

module Community
  module ManifestEventConfirmation
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(order_number: "EVT-12345", event_title: "Summer Music Festival", ticket_count: 2,
          recipient_email: "customer@example.com", event_date: "Jan 20, 2024", event_location: "Central Park, New York",
          organizer: { name: "Live Nation" })
      end

      def minimal
        render_component(order_number: "EVT-90210", event_title: "Dawn Flow: Griffith Park")
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module AssistantUiElementsPermissionGrant
    class Preview < Poetry::Core::Preview::Base
      REACH = [ "Event titles and times for the next 30 days", "Attendee names and email addresses" ].freeze

      def pending
        render_component(capability: "Read your calendar", requester: "Scheduling agent", reach: REACH, grant_url: "/permissions/calendar")
      end

      def no_url = render_component(capability: "Use your microphone", requester: "Voice mode", reach: [ "Live audio" ])

      def session = render_component(capability: "Read your calendar", requester: "Scheduling agent", reach: REACH, scope: "session")

      def denied = render_component(capability: "Read your calendar", requester: "Scheduling agent", reach: REACH, scope: "denied")
    end
  end
end

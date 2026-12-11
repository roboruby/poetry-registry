# frozen_string_literal: true

module Community
  module AstryxComponentDateTimeInput
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-meeting", name: "meeting_at", label: "Meeting time", placeholder: "Select a date",
                         clear: true, today: "2026-12-11")
      end

      def chosen
        render_component(id: "preview-departure", name: "departs_at", label: "Departure", value: "2026-03-21T14:30:45",
                         hour_format: :h24, seconds: true)
      end

      def bounded
        render_component(id: "preview-appointment", label: "Appointment", min: "2026-03-10T09:00", max: "2026-03-20T17:00",
                         value: "2026-03-20T16:00", today: "2026-03-11")
      end

      def error
        render_component(id: "preview-booked", label: "Meeting time", value: "2026-01-25T09:00", status: :error,
                         status_message: "This time slot is already booked")
      end

      def disabled
        render_component(id: "preview-locked", label: "Review deadline", value: "2026-05-01T17:00", disabled: true,
                         disabled_message: "You need the Editor role to change this")
      end

      def loading
        render_component(id: "preview-busy", label: "Ship time", value: "2026-05-01T08:00", loading: true, size: :lg)
      end
    end
  end
end

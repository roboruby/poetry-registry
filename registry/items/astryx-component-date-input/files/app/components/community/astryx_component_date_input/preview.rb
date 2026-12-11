# frozen_string_literal: true

module Community
  module AstryxComponentDateInput
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-start", name: "start_on", label: "Start date", placeholder: "Select a date", clear: true,
                         today: "2026-12-11")
      end

      def chosen
        render_component(id: "preview-event", name: "event_on", label: "Event date", value: "2026-04-06", clear: true,
                         date_format: :date_weekday)
      end

      def bounded
        render_component(id: "preview-booking", label: "Booking date", min: "2026-03-08", max: "2026-03-21",
                         today: "2026-03-11", entry_error_behavior: :blur_or_enter)
      end

      def error
        render_component(id: "preview-taken", label: "Event date", value: "2026-01-25", status: :error,
                         status_message: "This date is already booked")
      end

      def disabled
        render_component(id: "preview-locked", label: "Due date", value: "2026-05-01", disabled: true,
                         disabled_message: "You need the Editor role to change this")
      end

      def loading
        render_component(id: "preview-busy", label: "Ship date", value: "2026-05-01", loading: true, size: :lg)
      end
    end
  end
end

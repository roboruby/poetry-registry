# frozen_string_literal: true

module Community
  module AstryxComponentDateRangeInput
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-period", name: "period", label: "Date range", today: "2026-12-11",
                         presets: [ { label: "Last 7 days", start: "2026-12-05", end: "2026-12-11" },
                                    { label: "Last 30 days", start: "2026-11-12", end: "2026-12-11" } ])
      end

      def chosen
        render_component(id: "preview-trip", name: "trip", label: "Travel dates", value: { start: "2026-03-01", end: "2026-03-10" },
                         today: "2026-02-14")
      end

      def bounded
        render_component(id: "preview-stay", label: "Stay", min: "2026-03-01", max: "2026-04-30", max_range_span: 7,
                         today: "2026-03-11")
      end

      def error
        render_component(id: "preview-booking", label: "Booking period", value: { start: "2026-01-01", end: "2026-01-31" },
                         status: :error, status_message: "Selected dates are no longer available", today: "2026-03-11")
      end

      def disabled
        render_component(id: "preview-locked", label: "Reporting period", value: { start: "2026-05-01", end: "2026-05-31" },
                         disabled: true, disabled_message: "You need the Editor role to change this", today: "2026-03-11")
      end

      def loading
        render_component(id: "preview-busy", label: "Reporting period", value: { start: "2026-05-01", end: "2026-05-31" },
                         loading: true, size: :lg, today: "2026-03-11")
      end
    end
  end
end

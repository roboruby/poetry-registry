# frozen_string_literal: true

module Community
  module LiquidGlassDateReel
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(name: "send_at", label: "Send at", value: "2026-12-10T09:00", minute_step: 5)
      end

      def date
        render_component(name: "starts_on", label: "Starts", mode: :date, value: "2026-12-10", min: "2026-01-01",
                         max: "2027-12-31")
      end

      def time
        render_component(name: "opens_at", label: "Opens", mode: :time, value: "09:30", hour_cycle: 24,
                         minute_step: 15)
      end

      def disabled
        render_component(name: "sent_at", label: "Sent at", value: "2026-12-10T09:00", disabled: true)
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module ReactAriaCssDaterangepicker
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Trip dates", name: "trip")
      end

      def selected
        render_component(label: "Trip dates", name: "trip", value: Date.new(2026, 11, 12)..Date.new(2026, 11, 19),
                         description: "Check-in to check-out.")
      end

      def unavailable
        render_component(label: "Working days", name: "leave", value: Date.new(2026, 11, 12)..Date.new(2026, 11, 17),
                         unavailable: %i[saturday sunday], contiguous: false)
      end
    end
  end
end

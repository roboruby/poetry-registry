# frozen_string_literal: true

module Community
  module ReactAriaCssDatepicker
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(name: "event[date]", label: "Event date", value: Date.new(2026, 11, 12))
      end

      def empty
        render_component(name: "event[starts_on]", label: "Starts on", description: "Type a date or pick one.",
                         month: Date.new(2026, 11, 1))
      end

      def invalid
        render_component(name: "event[due_on]", label: "Due on", value: Date.new(2026, 10, 1),
                         error_message: "Must be in the future.")
      end

      def unavailable
        render_component(name: "appointment[date]", label: "Appointment date", month: Date.new(2026, 11, 1),
                         min: Date.new(2026, 11, 2),
                         unavailable: [ :saturday, :sunday, Date.new(2026, 11, 16)..Date.new(2026, 11, 18) ])
      end
    end
  end
end

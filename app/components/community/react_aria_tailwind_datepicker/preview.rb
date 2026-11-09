# frozen_string_literal: true

module Community
  module ReactAriaTailwindDatepicker
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(name: "event[date]", label: "Event date", value: Date.new(2026, 11, 12))
      end

      def description
        render_component(name: "event[starts_on]", label: "Starts on", description: "Pick the first day of the trip.",
                         month: Date.new(2026, 11, 1))
      end

      def disabled
        render_component(name: "event[locked_on]", label: "Locked", value: Date.new(2026, 11, 8), disabled: true)
      end
    end
  end
end

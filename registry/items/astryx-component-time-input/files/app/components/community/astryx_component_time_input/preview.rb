# frozen_string_literal: true

module Community
  module AstryxComponentTimeInput
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "preview-time", name: "time", label: "Time")
      end

      def bounded
        render_component(id: "preview-dinner", name: "dinner", label: "Dinner reservation", min: "17:00", max: "22:00",
                         value: "19:30", clear: true, increment: 15, entry_error_behavior: :blur_or_enter)
      end

      def formats
        render_component(id: "preview-seconds", label: "With seconds", value: "14:30:45", seconds: true, hour_format: :h24)
      end

      def loading
        render_component(id: "preview-saving", label: "Start time", value: "09:00", loading: true, size: :lg)
      end

      def error
        render_component(id: "preview-late", label: "Closing time", value: "22:00", status: :error,
                         status_message: "Time must be during business hours")
      end

      def disabled
        render_component(id: "preview-locked", label: "Start time", value: "10:00", disabled: true,
                         disabled_message: "You need the Editor role to change this")
      end

      def alone
        render_component(id: "preview-departure", label: "Departure", labelled_by: "preview-departure-heading", size: :sm,
                         described_by: "preview-departure-note")
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module KiboUiCalendar
    class Preview < Poetry::Core::Preview::Base
      PLANNED = { name: "Planned", color: "#6B7280" }.freeze
      IN_PROGRESS = { name: "In Progress", color: "#F59E0B" }.freeze
      DONE = { name: "Done", color: "#10B981" }.freeze

      FEATURES = [
        { id: "1", name: "Monetize frictionless architectures", start_at: "2026-11-02", end_at: "2026-12-08", status: DONE },
        { id: "2", name: "Synergize scalable deliverables", start_at: "2026-11-10", end_at: "2026-12-15", status: IN_PROGRESS },
        { id: "3", name: "Incubate visionary web services", start_at: "2026-11-20", end_at: "2026-12-15", status: PLANNED },
        { id: "4", name: "Streamline cross-platform paradigms", start_at: "2026-12-01", end_at: "2026-12-15", status: PLANNED },
        { id: "5", name: "Empower holistic channels", start_at: "2026-12-03", end_at: "2026-12-15", status: DONE },
        { id: "6", name: "Aggregate dynamic initiatives", start_at: "2026-12-05", end_at: "2027-01-12", status: IN_PROGRESS }
      ].freeze

      def default
        render_component(features: FEATURES, month: 12, year: 2026)
      end

      def headless
        render_component(features: FEATURES, month: 12, year: 2026, date_picker: false, pagination: false, start_day: 1)
      end
    end
  end
end

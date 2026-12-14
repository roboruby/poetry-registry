# frozen_string_literal: true

module Community
  module KiboUiGantt
    class Preview < Poetry::Core::Preview::Base
      PLANNED = { name: "Planned", color: "#6B7280" }.freeze
      IN_PROGRESS = { name: "In Progress", color: "#F59E0B" }.freeze
      DONE = { name: "Done", color: "#10B981" }.freeze

      FEATURES = [
        { id: "1", name: "Monetize frictionless architectures", start_at: "2026-09-14", end_at: "2027-01-08",
          status: DONE, group: "Platform", owner: { name: "Marian Kuhn" } },
        { id: "2", name: "Synergize scalable deliverables", start_at: "2026-11-10", end_at: "2027-03-15",
          status: IN_PROGRESS, group: "Platform" },
        { id: "3", name: "Incubate visionary web services", start_at: "2026-12-01", end_at: "2026-12-15",
          status: PLANNED, group: "Growth" },
        { id: "4", name: "Streamline cross-platform paradigms", start_at: "2026-10-20", end_at: "2027-02-05",
          status: PLANNED, group: "Growth" }
      ].freeze

      MARKERS = [ { id: "m1", date: "2026-11-20", label: "Launch" } ].freeze

      LANES = [
        { id: "s1", name: "Business trip", start_at: "2026-12-02", end_at: "2026-12-12", group: "Rooms", lane: "Room 101",
          status: { name: "Confirmed", color: "#10B981" } },
        { id: "s2", name: "Vacation", start_at: "2026-12-08", end_at: "2026-12-20", group: "Rooms", lane: "Room 101",
          status: { name: "Pending", color: "#F59E0B" } },
        { id: "s3", name: "Conference", start_at: "2026-12-05", end_at: "2026-12-09", group: "Rooms", lane: "Room 102",
          status: { name: "Confirmed", color: "#10B981" } }
      ].freeze

      def default
        render_component(features: FEATURES, markers: MARKERS, today: "2026-12-13", class: "h-96 border")
      end

      def quarterly
        render_component(features: FEATURES, today: "2026-12-13", range: :quarterly, class: "h-96 border")
      end

      def lanes_by_day
        render_component(features: LANES, today: "2026-12-07", range: :daily, read_only: true, class: "h-64 border")
      end

      def no_sidebar
        render_component(features: FEATURES, today: "2026-12-13", sidebar: false, class: "h-96 border")
      end
    end
  end
end

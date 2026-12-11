# frozen_string_literal: true

module Community
  module AstryxComponentTimestamp
    class Preview < Poetry::Core::Preview::Base
      NOW = Time.utc(2026, 3, 1, 12)

      def default = render_component(value: "2026-02-19T17:00:00Z", color: :primary, timezone_id: "America/New_York", now: NOW)
      def relative = render_component(value: NOW - 7200, time_format: :relative, color: :primary, now: NOW)

      def time_zones
        render_component(value: "2026-02-19T17:00:00Z", time_format: :date_time, color: :primary, timezone_id: "America/Los_Angeles",
                         tooltip_entries: [ { label: "Local" }, { label: "UTC", timezone_id: "UTC", copyable: true } ])
      end
    end
  end
end

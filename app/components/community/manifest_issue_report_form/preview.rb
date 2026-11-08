# frozen_string_literal: true

module Community
  module ManifestIssueReportForm
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          title: "Report an Issue",
          teams: %w[Engineering Product Design],
          locations: [ "New York - HQ", "Remote" ],
          categories: { "Software" => %w[Email VPN Browser], "Hardware" => %w[Computer Monitor] },
          impacts: [ { value: "high", label: "High - Major feature broken" }, { value: "low", label: "Low - Minor inconvenience" } ],
          urgencies: [ { value: "today", label: "Today" }, { value: "no-rush", label: "No rush" } ],
          frequencies: [ { value: "constant", label: "Constant" }, { value: "once", label: "Happened once" } ],
          attempted_actions: [ "Restarted the application", "Restarted computer" ]
        )
      end
    end
  end
end

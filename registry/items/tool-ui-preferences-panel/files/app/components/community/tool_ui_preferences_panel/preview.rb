# frozen_string_literal: true

module Community
  module ToolUiPreferencesPanel
    class Preview < Poetry::Core::Preview::Base
      SECTIONS = [
        { heading: "Notifications", items: [
          { id: "email", type: "switch", label: "Email alerts", description: "A message when a task finishes.", default_checked: true },
          { id: "digest", type: "toggle", label: "Digest", options: [ { value: "daily", label: "Daily" }, { value: "weekly", label: "Weekly" } ] }
        ] }
      ].freeze

      def default
        render_component(title: "Preferences", sections: SECTIONS)
      end

      def receipt
        render_component(title: "Preferences", sections: SECTIONS, choice: { "email" => false, "digest" => "weekly" })
      end
    end
  end
end

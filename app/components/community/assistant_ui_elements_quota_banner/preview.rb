# frozen_string_literal: true

module Community
  module AssistantUiElementsQuotaBanner
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(used: 12, limit: 50, unit: "messages", resets_in: "3h 12m", upgrade_label: "Upgrade", upgrade_url: "/billing/upgrade")
      end

      def tight
        render_component(used: 46, limit: 50, unit: "messages", resets_in: "3h 12m", upgrade_label: "Upgrade", upgrade_url: "/billing/upgrade")
      end

      def exhausted
        render_component(used: 50, limit: 50, unit: "messages", resets_in: "41m", upgrade_label: "Get more")
      end
    end
  end
end

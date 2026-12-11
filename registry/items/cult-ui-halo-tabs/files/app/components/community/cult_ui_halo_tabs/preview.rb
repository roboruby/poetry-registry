# frozen_string_literal: true

module Community
  module CultUiHaloTabs
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Account") do |tabs|
          tabs.with_tab("Overview") { "Project summary, health metrics, and rollouts." }
          tabs.with_tab("Usage") { "API volume, seat counts, and rate limits." }
          tabs.with_tab("Billing") { "Invoices, payment methods, and tax details." }
        end
      end

      def pill
        render_component(variant: :pill, label: "View") do |tabs|
          tabs.with_tab("Design") { "Tokens, spacing, and motion." }
          tabs.with_tab("Code") { "Implementation notes and props." }
          tabs.with_tab("Preview") { "Live preview of the active variant." }
        end
      end
    end
  end
end

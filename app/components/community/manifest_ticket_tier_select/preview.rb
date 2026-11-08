# frozen_string_literal: true

module Community
  module ManifestTicketTierSelect
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(tiers: [ { name: "General Admission", price: 45, fee: 5, available: 100, max_per_order: 10 },
                                  { name: "VIP", price: 150, fee: 15, available: 20, max_per_order: 4, description: "Includes backstage access" } ])
      end

      def concert
        render_component(event: { title: "Concert Night", date: "Friday, Feb 6 · 8pm", currency: "USD" },
                         tiers: [ { name: "Early Bird", price: 35, fee: 4, available: 30, sales_end_date: "Jan 20" },
                                  { name: "VIP", price: 120, fee: 10, available: 50, max_per_order: 4, description: "Includes backstage access" } ],
                         selections: { 0 => 2 })
      end
    end
  end
end

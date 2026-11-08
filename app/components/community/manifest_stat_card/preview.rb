# frozen_string_literal: true

module Community
  module ManifestStatCard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(stats: [
          { label: "Revenue", value: "$12,345", change: 12.5, trend: :up },
          { label: "Orders", value: "1,234", change: -3.2, trend: :down },
          { label: "Customers", value: "567", change: 8.1, trend: :up }
        ])
      end
    end
  end
end

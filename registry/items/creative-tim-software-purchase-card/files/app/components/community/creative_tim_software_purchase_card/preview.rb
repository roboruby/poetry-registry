# frozen_string_literal: true

module Community
  module CreativeTimSoftwarePurchaseCard
    class Preview < Poetry::Core::Preview::Base
      def default = render_component

      def flat_rate
        render_component(software_name: "Design Studio Pro", start_date: "2025-03-01", seats: 12,
                         pricing_type: "flat-rate", price: "$9,600")
      end

      def posting
        render_component(approve_url: "/purchases/42/approve", discard_url: "/purchases/42", discard_method: :delete)
      end
    end
  end
end

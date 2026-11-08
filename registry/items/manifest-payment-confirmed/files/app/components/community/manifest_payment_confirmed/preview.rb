# frozen_string_literal: true

module Community
  module ManifestPaymentConfirmed
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(order_id: "ORD-2024-5678", product_name: "Running Shoes", product_description: "Nike · Size 10 · Black",
          product_image: "https://ui.manifest.build/demo/shoe-1.png", price: 129.99, delivery_date: "Wed. Jan 18", currency: "USD")
      end

      def compressed
        render_component(variant: "compressed", order_id: "ORD-2024-5678", product_name: "Running Shoes",
          product_image: "https://ui.manifest.build/demo/shoe-1.png", price: 129.99, delivery_date: "Wed. Jan 18", currency: "USD")
      end
    end
  end
end

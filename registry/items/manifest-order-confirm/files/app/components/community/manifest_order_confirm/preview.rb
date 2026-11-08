# frozen_string_literal: true

module Community
  module ManifestOrderConfirm
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(product_name: "Air Force 1 '07", product_image: "https://ui.manifest.build/demo/shoe-1.png",
          price: 299, delivery_date: "Jan 20, 2024")
      end

      def full
        render_component(product_name: "Wireless Earbuds", product_variant: "White", quantity: 2, price: 149.99,
          delivery_date: "Fri. Jan 20", delivery_address: "123 Main St, New York 10001")
      end
    end
  end
end

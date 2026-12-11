# frozen_string_literal: true

module Community
  module CultUiIllustrationFluidRendering
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def sized = render_component(width: 336, height: 146)
      def other_words = render_component(labels: [ "Storefront", "Catalog", "CMS", "Checkout" ])
    end
  end
end

# frozen_string_literal: true

module Community
  module ManifestProductList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def grid
        render_component(variant: :grid, selected_index: 1)
      end

      def carousel
        render_component(variant: :carousel)
      end

      def picker
        render_component(variant: :picker)
      end
    end
  end
end

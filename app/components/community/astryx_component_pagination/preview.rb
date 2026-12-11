# frozen_string_literal: true

module Community
  module AstryxComponentPagination
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(page: 3, total_items: 200, page_size: 10)
      end

      def count_with_page_size
        render_component(page: 1, total_items: 350, page_size: 10, page_size_options: [ 10, 25, 50, 100 ], variant: :count)
      end

      def compact
        render_component(page: 5, total_pages: 10, variant: :compact, first_last: true)
      end

      def dots
        render_component(page: 3, total_pages: 8, variant: :dots)
      end

      def input
        render_component(page: 1, total_pages: 10, variant: :input)
      end

      def small
        render_component(page: 10, total_pages: 20, size: :sm)
      end

      def links
        render_component(page: 2, total_pages: 12, path: ->(page) { "?page=#{page}" })
      end
    end
  end
end

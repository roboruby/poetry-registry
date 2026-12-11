# frozen_string_literal: true

module Community
  module CultUiLogoCarousel
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def three_columns
        render_component(column_count: 3)
      end

      def chosen_logos
        render_component(column_count: 2, logos: %i[stripe vercel nextjs openai])
      end
    end
  end
end

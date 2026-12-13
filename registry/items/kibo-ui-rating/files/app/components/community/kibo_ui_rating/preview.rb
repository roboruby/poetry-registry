# frozen_string_literal: true

module Community
  module KiboUiRating
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(value: 3)
      end

      def hearts
        render_component(value: 3, icon: :heart, size: 30)
      end

      def read_only
        render_component(value: 4, read_only: true, label: "Average rating")
      end

      def in_a_form
        render_component(value: 0, name: "stars")
      end
    end
  end
end

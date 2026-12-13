# frozen_string_literal: true

module Community
  module ReuiRating
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(value: 4)
      end

      def decimal
        render_component(value: 3.5, show_value: true)
      end

      def editable
        render_component(value: 0, editable: true, show_value: true, name: "stars", label: "Your rating")
      end

      def large_in_warning
        render_component(value: 3, size: :lg, color: "var(--warning)")
      end
    end
  end
end

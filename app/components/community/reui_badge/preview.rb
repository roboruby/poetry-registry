# frozen_string_literal: true

module Community
  module ReuiBadge
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component { "Badge" }
      end

      def light_tint
        render_component(variant: :success_light) { "Success" }
      end

      def outline_status
        render_component(variant: :destructive_outline) { "Failed" }
      end

      def large_pill
        render_component(size: :lg, radius: :full) { "New" }
      end

      def link
        render_component(variant: :outline, href: "#badges") { "Badge" }
      end
    end
  end
end

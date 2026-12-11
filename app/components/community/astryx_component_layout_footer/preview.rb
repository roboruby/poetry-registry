# frozen_string_literal: true

module Community
  module AstryxComponentLayoutFooter
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(divider: true) { "Footer actions" }
      end

      def with_padding
        render_component(divider: true, padding: 2) { "Padding 2 on every edge" }
      end

      def fixed_height
        render_component(divider: true, height: 64) { "64px tall" }
      end
    end
  end
end

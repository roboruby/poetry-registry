# frozen_string_literal: true

module Community
  module SvglStrapi
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def small = render_component(size: 24)
    end
  end
end

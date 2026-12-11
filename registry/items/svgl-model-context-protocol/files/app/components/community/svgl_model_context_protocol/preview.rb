# frozen_string_literal: true

module Community
  module SvglModelContextProtocol
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def small = render_component(size: 24)
      def wordmark = render_component(wordmark: true)
    end
  end
end

# frozen_string_literal: true

module Community
  module AstryxComponentSpinner
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(size: :lg)

      def small = render_component(size: :sm)

      def subtle = render_component(size: :lg, shade: :subtle)

      def with_label = render_component(size: :lg, label: "Loading results")
    end
  end
end

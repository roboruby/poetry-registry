# frozen_string_literal: true

module Community
  module ReactAriaCssProgresscircle
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: 40, label: "Upload")
      def large = render_component(value: 75, size: 48, label: "Upload")
      def indeterminate = render_component(indeterminate: true, size: 32)
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiLightRays
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def dense = render_component(count: 12, seed: 3, blur: 24)
    end
  end
end

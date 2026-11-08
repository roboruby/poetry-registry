# frozen_string_literal: true

module Community
  module MagicuiMeteors
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def steep = render_component(number: 12, angle: 235)
    end
  end
end

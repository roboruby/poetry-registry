# frozen_string_literal: true

module Community
  module MagicuiGlobe
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(label: "Ten cities the globe marks")
      end
    end
  end
end

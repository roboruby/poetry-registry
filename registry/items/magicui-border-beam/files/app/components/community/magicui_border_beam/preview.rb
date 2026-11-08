# frozen_string_literal: true

module Community
  module MagicuiBorderBeam
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(size: 100)
    end
  end
end

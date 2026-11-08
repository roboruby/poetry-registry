# frozen_string_literal: true

module Community
  module MagicuiAnimatedBeam
    # The beam needs two ends in a container, so each example is a
    # template in previews/.
    class Preview < Poetry::Core::Preview::Base
      def default = render_with_template
    end
  end
end

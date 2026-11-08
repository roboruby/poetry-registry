# frozen_string_literal: true

module Community
  module MagicuiNoiseTexture
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def fine = render_component(frequency: 0.9, slope: 0.3)
    end
  end
end

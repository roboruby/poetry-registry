# frozen_string_literal: true

module Community
  module CultUiGlobe
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def titled
        render_component(title: "CULT PRO", orbit_phrase: "Ship-ready sections · ")
      end
    end
  end
end

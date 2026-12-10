# frozen_string_literal: true

module Community
  module CultUiDistortedGlass
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(class: "block h-24 w-full")
    end
  end
end

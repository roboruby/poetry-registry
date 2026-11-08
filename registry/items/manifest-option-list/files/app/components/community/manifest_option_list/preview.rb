# frozen_string_literal: true

module Community
  module ManifestOptionList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def multiple
        render_component(multiple: true, selected: [ 0, 2 ])
      end
    end
  end
end

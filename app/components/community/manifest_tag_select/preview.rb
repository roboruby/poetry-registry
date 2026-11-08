# frozen_string_literal: true

module Community
  module ManifestTagSelect
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def single
        render_component(mode: "single", selected: [ "2" ])
      end
    end
  end
end

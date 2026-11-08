# frozen_string_literal: true

module Community
  module MagicuiDock
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Apps")
    end
  end
end

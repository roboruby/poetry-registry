# frozen_string_literal: true

module Community
  module MagicuiAuroraText
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Aurora" }
      def fast = render_component(speed: 2) { "Faster" }
      def custom = render_component(colors: [ "#f59e0b", "#ef4444", "#8b5cf6" ]) { "Custom" }
    end
  end
end

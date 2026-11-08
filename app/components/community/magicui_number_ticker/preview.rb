# frozen_string_literal: true

module Community
  module MagicuiNumberTicker
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: 100, class: "text-8xl font-medium tracking-tighter")
      def decimal = render_component(value: 5.67, decimal_places: 2, class: "text-6xl font-medium")
      def down = render_component(value: 100, direction: :down, class: "text-6xl font-medium")
    end
  end
end

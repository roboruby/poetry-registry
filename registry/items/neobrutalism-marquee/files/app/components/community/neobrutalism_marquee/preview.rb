# frozen_string_literal: true

module Community
  module NeobrutalismMarquee
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(items: [ "Item 1", "Item 2", "Item 3", "Item 4", "Item 5" ])
    end
  end
end

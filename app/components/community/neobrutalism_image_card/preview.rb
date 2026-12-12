# frozen_string_literal: true

module Community
  module NeobrutalismImageCard
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(src: "https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=600", caption: "Image")
    end
  end
end

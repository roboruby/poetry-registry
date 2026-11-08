# frozen_string_literal: true

module Community
  module MagicuiAndroid
    class Preview < Poetry::Core::Preview::Base
      def blank = render_component(class: "w-64")
      def screenshot = render_component(src: "https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=600", class: "w-64")
    end
  end
end

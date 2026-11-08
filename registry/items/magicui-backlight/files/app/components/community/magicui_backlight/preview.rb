# frozen_string_literal: true

module Community
  module MagicuiBacklight
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(class: "w-64") { "<img src='https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=600' alt='' class='rounded-xl'>".html_safe }
    end
  end
end

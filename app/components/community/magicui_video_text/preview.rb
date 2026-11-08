# frozen_string_literal: true

module Community
  module MagicuiVideoText
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(src: "https://cdn.magicui.design/ocean-small.webm", text: "Poetry", class: "h-40 w-full")
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiSafari
    class Preview < Poetry::Core::Preview::Base
      def blank = render_component(url: "example.com", class: "w-full max-w-xl")
      def simple = render_component(url: "example.com", mode: "simple", class: "w-full max-w-xl")
      def screenshot = render_component(url: "example.com", src: "https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1200", class: "w-full max-w-xl")
    end
  end
end

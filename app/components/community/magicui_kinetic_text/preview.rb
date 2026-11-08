# frozen_string_literal: true

module Community
  module MagicuiKineticText
    class Preview < Poetry::Core::Preview::Base
      def headline = render_component(text: "Kinetic Text", class: "text-5xl")
      def small = render_component(text: "Hover the letters", tag: :p, class: "text-2xl")
    end
  end
end

# frozen_string_literal: true

module Community
  module MagicuiTextAnimate
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Fade in by word")
      def blur_in_up = render_component(text: "Blur in by character", by: :character, animation: :blur_in_up, tag: :h2)
      def scale_up = render_component(text: "Scale up by text", by: :text, animation: :scale_up, once: true)
      def slide_left = render_component(text: "Slide left\nby line", by: :line, animation: :slide_left)
    end
  end
end

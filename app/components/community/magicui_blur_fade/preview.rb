# frozen_string_literal: true

module Community
  module MagicuiBlurFade
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Hello World" }
      def delayed = render_component(delay: 0.25) { "Nice to meet you" }
      def from_below = render_component(direction: :up, offset: 24, blur: "10px") { "From below" }
      def on_scroll = render_component(in_view: true, delay: 0.25) { "When it scrolls into view" }
    end
  end
end

# frozen_string_literal: true

module Community
  module MotionPrimitivesTextEffect
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Animate your ideas with motion-primitives", per: :char)
      def blur = render_component(text: "Animate your ideas with motion-primitives", preset: :blur, tag: :h3)
      def fade_in_blur = render_component(text: "Animate your ideas with motion-primitives", preset: :fade_in_blur,
                                          speed_reveal: 1.1, speed_segment: 0.3)
      def per_line = render_component(text: "now live on motion-primitives!\nnow live on motion-primitives!",
                                      per: :line, preset: :slide)
    end
  end
end

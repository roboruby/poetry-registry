# frozen_string_literal: true

module Community
  module CultUiTextAnimate
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "Whip In Up")
      end

      def roll_in
        render_component(text: "Roll In", type: :roll_in)
      end

      def pop_in
        render_component(text: "Pop In", type: :pop_in)
      end

      def fade_in
        render_component(text: "Fade In", type: :fade_in)
      end
    end
  end
end

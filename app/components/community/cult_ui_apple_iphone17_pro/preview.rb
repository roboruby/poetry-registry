# frozen_string_literal: true

module Community
  module CultUiAppleIphone17Pro
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "w-72")
      end

      def gold_expanded
        render_component(frame_color: :gold, island_size: :expanded, class: "w-72")
      end

      def blue_ultra
        render_component(frame_color: :blue, island_size: :ultra,
                         island_steps: %i[default expanded large ultra], class: "w-80")
      end
    end
  end
end

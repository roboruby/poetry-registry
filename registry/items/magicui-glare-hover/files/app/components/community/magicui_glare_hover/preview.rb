# frozen_string_literal: true

module Community
  module MagicuiGlareHover
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(class: "rounded-xl p-8 text-lg font-medium") { "Hover me" }
      end

      def play_once
        render_component(play_once: true, class: "rounded-xl p-8 text-lg font-medium") { "Sweeps once" }
      end
    end
  end
end

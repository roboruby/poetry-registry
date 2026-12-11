# frozen_string_literal: true

module Community
  module CultUiTimer
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(id: "timer-preview", format: :mm_ss)
      end

      def variants
        render_component(variant: :outline, size: :lg, time: "01:23", loading: true)
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module MotionPrimitivesMagnetic
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component { embed(Poetry::Ui::Button::Component.new.with_content("Hover me")) }
      end
    end
  end
end

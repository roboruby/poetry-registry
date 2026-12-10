# frozen_string_literal: true

module Community
  module CultUiAppleKeyboard
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def narrow
        render_component(class: "w-80")
      end
    end
  end
end

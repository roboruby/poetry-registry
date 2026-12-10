# frozen_string_literal: true

module Community
  module CultUiAppleProDisplayXdr
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component
      end

      def grading
        render_component(initial_mode: :grading)
      end

      def photo
        render_component(initial_mode: :photo, class: "max-w-md")
      end
    end
  end
end

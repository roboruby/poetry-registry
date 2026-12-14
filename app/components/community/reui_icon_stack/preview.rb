# frozen_string_literal: true

module Community
  module ReuiIconStack
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component { helpers.poetry_icon(name: :layers, class: "size-4") }
      end

      def large_primary
        render_component(class: "h-28 w-24 text-primary") { helpers.poetry_icon(name: :inbox, class: "size-6 text-primary") }
      end

      def empty
        render_component
      end
    end
  end
end

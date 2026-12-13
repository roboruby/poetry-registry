# frozen_string_literal: true

module Community
  module KiboUiCursor
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(name: "@haydenbleasel", message: "Can we adjust the color?")
      end

      def pointer_only
        render_component
      end

      def name_only
        render_component(name: "Hayden")
      end

      def message_only
        render_component(message: "That looks great!")
      end

      def tinted
        render_component(name: "@leerob", message: "One more thing...", pointer_class: "text-rose-500",
                         body_class: "bg-rose-50 text-rose-700")
      end
    end
  end
end

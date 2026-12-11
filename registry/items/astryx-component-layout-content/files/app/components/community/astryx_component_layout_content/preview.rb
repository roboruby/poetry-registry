# frozen_string_literal: true

module Community
  module AstryxComponentLayoutContent
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do
          "The main region pads and scrolls what it holds."
        end
      end

      def full_bleed
        render_component(padding: 0) do
          "Edge to edge: padding 0."
        end
      end

      def landmark
        render_component(role: "main", label: "Orders", scrollable: false) do
          "The page's primary content, named Orders."
        end
      end
    end
  end
end

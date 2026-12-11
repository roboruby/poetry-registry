# frozen_string_literal: true

module Community
  module AstryxComponentLayoutPanel
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(divider: true, width: 140) do
          "Panel content"
        end
      end

      def full_bleed
        render_component(padding: 0, width: 140) do
          "Edge to edge: padding 0."
        end
      end

      def landmark
        render_component(role: "navigation", label: "Sections", divider: true, width: "10rem") do
          "A navigation landmark named Sections."
        end
      end
    end
  end
end

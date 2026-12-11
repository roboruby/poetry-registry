# frozen_string_literal: true

module Community
  module CultUiFluidAiWorkloads
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def sized = render_component(width: 400, height: 200)
      def recoloured = render_component(line_color_top: "#7c3aed", line_color_bottom: "#16a34a")
    end
  end
end

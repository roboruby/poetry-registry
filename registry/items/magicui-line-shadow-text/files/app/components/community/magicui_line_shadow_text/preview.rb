# frozen_string_literal: true

module Community
  module MagicuiLineShadowText
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(text: "Poetry", class: "text-5xl font-bold")
      def heading = render_component(text: "Line Shadow", tag: "h2", shadow_color: "var(--chart-1)", class: "text-4xl font-bold")
    end
  end
end

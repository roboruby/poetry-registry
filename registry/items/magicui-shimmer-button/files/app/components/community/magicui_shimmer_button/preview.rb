# frozen_string_literal: true

module Community
  module MagicuiShimmerButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Shimmer Button" }
      def custom = render_component(shimmer_color: "var(--chart-1)", background: "var(--chart-5)", border_radius: "12px") { "Subscribe" }
    end
  end
end

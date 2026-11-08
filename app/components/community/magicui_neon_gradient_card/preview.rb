# frozen_string_literal: true

module Community
  module MagicuiNeonGradientCard
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(class: "max-w-sm min-h-60") { "Neon Gradient Card" }
    end
  end
end

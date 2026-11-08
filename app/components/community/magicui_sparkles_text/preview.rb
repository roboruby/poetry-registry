# frozen_string_literal: true

module Community
  module MagicuiSparklesText
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Sparkles" }
      def many = render_component(sparkles_count: 20, class: "text-4xl") { "Magic UI" }
    end
  end
end

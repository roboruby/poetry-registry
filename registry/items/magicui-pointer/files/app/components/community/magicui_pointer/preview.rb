# frozen_string_literal: true

module Community
  module MagicuiPointer
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def emoji = render_component { helpers.tag.span("👆", class: "text-2xl") }
    end
  end
end

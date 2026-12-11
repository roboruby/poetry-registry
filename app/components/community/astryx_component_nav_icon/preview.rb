# frozen_string_literal: true

module Community
  module AstryxComponentNavIcon
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(icon: :search)
      def markup = render_component { "M" }
    end
  end
end

# frozen_string_literal: true

module Community
  module LucideAnimatedPlus
    class Preview < Poetry::Core::Preview::Base
      def default = render_component
      def large = render_component(size: 40)
      def host = render_component(size: 20, trigger: :host)
    end
  end
end

# frozen_string_literal: true

module Community
  module AstryxComponentKbd
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(keys: "mod+k")
      def modifiers = render_component(keys: "mod+shift+p")
      def special = render_component(keys: "shift+enter")
    end
  end
end

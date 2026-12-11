# frozen_string_literal: true

module Community
  module AstryxComponentCode
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "npm install @astryxdesign/core" }
      def secondary = render_component(color: :secondary) { "variant" }
      def inherit_size = render_component(size: :inherit) { "inline code" }
    end
  end
end

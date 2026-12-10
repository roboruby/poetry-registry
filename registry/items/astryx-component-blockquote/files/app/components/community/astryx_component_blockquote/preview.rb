# frozen_string_literal: true

module Community
  module AstryxComponentBlockquote
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Design is not just what it looks like and feels like. Design is how it works." }

      def with_cite = render_component(cite: "Steve Jobs") { "The people who are crazy enough to think they can change the world are the ones who do." }
    end
  end
end

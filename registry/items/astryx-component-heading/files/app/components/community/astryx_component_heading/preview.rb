# frozen_string_literal: true

module Community
  module AstryxComponentHeading
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(level: 1) { "Heading Level 1" }
      def display = render_component(level: 1, type: :display_1) { "Hero Title" }
      def clamped = render_component(level: 2, max_lines: 1, class: "max-w-72") { "Very Long Section Title That Will Be Cut To One Line" }
    end
  end
end

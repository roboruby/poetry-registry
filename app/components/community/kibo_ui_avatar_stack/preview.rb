# frozen_string_literal: true

module Community
  module KiboUiAvatarStack
    class Preview < Poetry::Core::Preview::Base
      PEOPLE = [ "Hayden Bleasel", "Shad Cn", "Lee Robinson", "Serafim Cloud" ].freeze

      def default
        render_component { |stack| people(stack) }
      end

      def animated
        render_component(animate: true) { |stack| people(stack) }
      end

      def large
        render_component(size: 56) { |stack| people(stack) }
      end

      private

      def people(stack)
        PEOPLE.each { |name| stack.with_avatar(label: name) }
      end
    end
  end
end

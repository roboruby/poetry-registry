# frozen_string_literal: true

module Community
  module AstryxComponentAvatarGroup
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(size: :lg) do |group|
          safe_join([ group.avatar(name: "Alex Daniels"), group.avatar(name: "Ann Smith"), group.avatar(name: "Carol Davis"),
                      group.overflow(count: 2) ])
        end
      end

      def links
        render_component(size: :lg, label: "Reviewers") do |group|
          safe_join([ group.avatar(name: "Alex Daniels", href: "/team/alex"), group.avatar(name: "Ann Smith", href: "/team/ann"),
                      group.overflow(count: 15, button: true) ])
        end
      end

      def square
        render_component(size: :sm, shape: :square) do |group|
          safe_join([ group.avatar(name: "Alex Daniels"), group.avatar(name: "Ann Smith"), group.overflow(count: 12, text: "12+") ])
        end
      end
    end
  end
end

# frozen_string_literal: true

module Community
  module SupabaseRealtimeAvatarStackNextjs
    class Preview < Poetry::Core::Preview::Base
      PEOPLE = [
        { name: "Ada Lovelace" }, { name: "Grace Hopper" }, { name: "Alan Turing" },
        { name: "Katherine Johnson" }, { name: "Linus Torvalds" }
      ].freeze

      def default = render_component(avatars: PEOPLE)
      def horizontal = render_component(avatars: PEOPLE, orientation: :horizontal)
      def single = render_component(avatars: PEOPLE.first(1))
    end
  end
end

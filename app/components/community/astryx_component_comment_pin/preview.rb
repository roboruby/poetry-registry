# frozen_string_literal: true

module Community
  module AstryxComponentCommentPin
    class Preview < Poetry::Core::Preview::Base
      PEOPLE = [
        { id: "ami", name: "Ami Pena" },
        { id: "drew", name: "Drew Young" },
        { id: "nam", name: "Nam Tran" },
        { id: "jihoo", name: "Jihoo Song" }
      ].freeze

      def default = render_component(label: "Open comment from Nam Tran", participants: PEOPLE.last(1))

      def grouped
        render_component(label: "Open 5 comments from Ami, Drew and 2 others, 2 unread", participants: PEOPLE, thread_count: 5, unread_count: 2)
      end

      def highlighted = render_component(label: "Open comment from Ami Pena", participants: PEOPLE.first(1), highlighted: true)
      def disabled = render_component(label: "Open comment from Ami Pena", participants: PEOPLE.first(1), disabled: true)
    end
  end
end

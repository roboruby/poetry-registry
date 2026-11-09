# frozen_string_literal: true

module Community
  module AssistantUiElementsConversationSearch
    class Preview < Poetry::Core::Preview::Base
      HITS = [
        { id: "m2", before: "Run the ", match: "deploy", after: " from a clean worktree.", position: 12 },
        { id: "m5", before: "The ", match: "deploy", after: " finished in two minutes.", position: 48 },
        { id: "m9", before: "Roll back the ", match: "deploy", after: " if health checks fail.", position: 85 }
      ].freeze

      def default = render_component(query: "deploy", hits: HITS, active_index: 1, url: "/threads/1/search")
      def empty = render_component(query: "zebra", hits: [], url: "/threads/1/search")
    end
  end
end

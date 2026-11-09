# frozen_string_literal: true

module Community
  module AssistantUiElementsFileTree
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          nodes: [ { path: "src", name: "src", depth: 0, kind: "folder" },
                   { path: "src/thread.rb", name: "thread.rb", depth: 1, kind: "file", additions: 12, deletions: 3 },
                   { path: "README.md", name: "README.md", depth: 0, kind: "file", additions: 2 } ],
          visible_count: 3, total_additions: 14, total_deletions: 3
        )
      end
    end
  end
end

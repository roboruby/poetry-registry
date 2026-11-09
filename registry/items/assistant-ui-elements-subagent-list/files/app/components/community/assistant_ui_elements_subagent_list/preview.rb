# frozen_string_literal: true

module Community
  module AssistantUiElementsSubagentList
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          agents: [ { name: "Search the codebase", model: "haiku" }, { name: "Read the failing tests", model: "sonnet" } ],
          completed_count: 1,
          progress: [ 100, 45 ],
          id: "subagents_preview"
        )
      end
    end
  end
end

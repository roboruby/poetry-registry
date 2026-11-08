# frozen_string_literal: true

module Community
  module AssistantUiMermaidDiagram
    class Preview < Poetry::Core::Preview::Base
      FLOWCHART = "flowchart TD\n  A[User asks] --> B{Needs a tool?}\n  B -->|yes| C[Call search_docs]\n  B -->|no| D[Write the answer]\n"

      def default = render_component(code: FLOWCHART, part: { id: "p1", type: "text", status: "complete" })

      def streaming = render_component(code: "flowchart TD\n  A[User asks] -->", part: { id: "p2", type: "text", status: "running" })
    end
  end
end

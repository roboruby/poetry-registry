# frozen_string_literal: true

module Community
  module AssistantUiElementsMermaidDiagram
    class Preview < Poetry::Core::Preview::Base
      FLOWCHART = <<~MERMAID
        flowchart TD
          A[User asks a question] --> B{Needs a tool?}
          B -->|yes| C[Call search_docs]
          C --> D[Read the result]
          D --> B
          B -->|no| E[Write the answer]
      MERMAID

      def default
        render_component(code: FLOWCHART)
      end

      def streaming
        render_component(code: "flowchart TD\n  A[User asks] -->", streaming: true)
      end
    end
  end
end

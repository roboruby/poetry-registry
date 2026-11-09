# frozen_string_literal: true

module Community
  module AssistantUiTaskCard
    class Preview < Poetry::Core::Preview::Base
      def completed
        render_component(part: {
          id: "t1", type: "tool-call", tool_call_id: "t1", tool_name: "research", args: { topic: "Solid Queue" },
          status: "complete", result: "Solid Queue fits a single-database app.",
          messages: [ { id: "m1", role: "user", parts: [ { type: "text", text: "Compare the two queues." } ] } ]
        })
      end

      def group
        render_component(parts: %w[running complete error].map.with_index do |status, i|
          { id: "g#{i}", type: "tool-call", tool_call_id: "g#{i}", tool_name: "task", args: { description: "Task #{i + 1}" },
            status: status, error: (status == "error" ? "Rate limited" : nil), messages: [] }
        end)
      end
    end
  end
end

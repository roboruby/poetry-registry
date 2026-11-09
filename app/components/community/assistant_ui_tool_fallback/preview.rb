# frozen_string_literal: true

module Community
  module AssistantUiToolFallback
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(part: { id: "tc_1", type: "tool-call", tool_call_id: "call_1", tool_name: "get_weather",
                                 args: { city: "Lisbon", unit: "celsius" }, result: { temperature: 21, conditions: "Sunny" },
                                 status: "complete", elapsed_ms: 1840 }, open: true)
      end

      def approval
        render_component(part: { id: "tc_2", type: "tool-call", tool_call_id: "call_2", tool_name: "delete_file",
                                 args: { path: "tmp/cache.db" }, status: "requires-action",
                                 approval: { id: "ap_2", prompt: "Delete tmp/cache.db?",
                                             options: [ { id: "once", kind: "allow-once" }, { id: "never", kind: "reject-once" } ] } },
                         approval_url: "/tool_calls/call_2/approval")
      end
    end
  end
end

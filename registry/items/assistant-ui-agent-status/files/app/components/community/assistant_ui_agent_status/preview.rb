# frozen_string_literal: true

module Community
  module AssistantUiAgentStatus
    class Preview < Poetry::Core::Preview::Base
      def pill
        now = (Time.now.to_f * 1000).to_i
        render_component(tasks: [
          { id: "t1", message_id: "m1", tool_name: "task", args: { description: "Audit the billing module" },
            status: "running", timing: { started_at: now - 12_000 }, depth: 0 }
        ])
      end

      def tray
        now = (Time.now.to_f * 1000).to_i
        render_component(tray: true, tasks: [
          { id: "t1", message_id: "m1", tool_name: "task", args: { description: "Find flaky specs", subagent_type: "explorer" },
            status: "complete", timing: { started_at: now - 90_000, completed_at: now - 40_000 }, depth: 0 },
          { id: "t2", message_id: "m1", tool_name: "task", args: { description: "Draft the release notes" },
            status: "running", timing: { started_at: now - 8_000 }, depth: 0 }
        ])
      end
    end
  end
end

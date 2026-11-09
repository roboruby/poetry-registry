# frozen_string_literal: true

module Community
  module AssistantUiElementsSpeakerIdentity
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(turns: [
          { id: "t1", kind: "user", name: "Maya", text: "Can you find out why the nightly export failed?" },
          { id: "t2", kind: "agent", name: "Assistant", detail: "claude-sonnet", text: "I'll check the job logs." },
          { id: "t3", kind: "tool", name: "query_database", detail: "tool · 212ms", text: "3 users have no email." }
        ])
      end
    end
  end
end

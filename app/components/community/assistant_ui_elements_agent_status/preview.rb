# frozen_string_literal: true

module Community
  module AssistantUiElementsAgentStatus
    class Preview < Poetry::Core::Preview::Base
      def working
        render_component(state: "working", label: "Searching the docs", elapsed: "0:12")
      end

      def waiting
        render_component(state: "waiting", label: "Waiting for approval", elapsed: "0:41")
      end

      def done
        render_component(state: "done", label: "Finished in 3 steps")
      end

      def failed
        render_component(state: "failed", label: "Could not reach the server")
      end
    end
  end
end

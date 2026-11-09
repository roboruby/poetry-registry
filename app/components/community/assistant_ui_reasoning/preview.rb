# frozen_string_literal: true

module Community
  module AssistantUiReasoning
    class Preview < Poetry::Core::Preview::Base
      PARTS = [
        { id: "r1", type: "reasoning", status: "complete", duration: 4, text: "They land late **Friday**, so Saturday stays on foot." },
        { id: "r2", type: "reasoning", status: "complete", duration: 2, text: "- Alfama for the viewpoint\n- Baixa for Sunday" }
      ].freeze

      def default
        render_component(message: { id: "m1", role: "assistant", status: "complete", parts: PARTS })
      end

      def streaming
        parts = [ PARTS.first, PARTS.last.merge(status: "running", duration: nil) ]
        render_component(message: { id: "m2", role: "assistant", status: "running", parts: parts })
      end
    end
  end
end

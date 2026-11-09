# frozen_string_literal: true

module Community
  module AssistantUiElementsToolGroup
    class Preview < Poetry::Core::Preview::Base
      TOOLS = [
        { id: "g1", name: "grep", target: "retry_on ActiveJob::DeserializationError", state: "done", duration_ms: 42 },
        { id: "g2", name: "read_file", target: "app/jobs/sync_inventory_job.rb", state: "done", duration_ms: 8 },
        { id: "g3", name: "web_search", target: "solid queue retry polynomially_longer", state: "running" }
      ].freeze

      def default
        render_component(label: "Exploring the job retries", tools: TOOLS, open: true)
      end

      def closed
        render_component(label: "Exploring the job retries", tools: TOOLS.map { |t| t.merge(state: "done") })
      end
    end
  end
end

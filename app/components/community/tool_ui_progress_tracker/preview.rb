# frozen_string_literal: true

module Community
  module ToolUiProgressTracker
    class Preview < Poetry::Core::Preview::Base
      STEPS = [
        { id: "fetch", label: "Fetch the sources", status: "completed" },
        { id: "parse", label: "Parse the pages", status: "in-progress", description: "Reading 12 of 40 pages." },
        { id: "index", label: "Build the index", status: "pending", description: "Waits for the parse." }
      ].freeze

      def default
        render_component(id: "progress-preview", steps: STEPS, elapsed_time: 12_400)
      end

      def receipt
        render_component(id: "progress-preview-receipt", steps: STEPS.map { _1.merge(status: "completed") },
          elapsed_time: 83_000, choice: { outcome: "success", summary: "Indexed 40 pages" })
      end
    end
  end
end
